import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../groups/domain/entities/group.dart';
import '../../domain/entities/attendance_entities.dart';
import '../cubit/attendance_sheet_cubit.dart';
import '../widgets/attendance_widgets.dart';

class AttendanceSheetPage extends StatefulWidget {
  final Group group;
  const AttendanceSheetPage({super.key, required this.group});

  @override
  State<AttendanceSheetPage> createState() => _AttendanceSheetPageState();
}

class _AttendanceSheetPageState extends State<AttendanceSheetPage> {
  late final AttendanceSheetCubit _cubit = sl<AttendanceSheetCubit>();
  late DateTime _date;

  static DateTime _dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  void initState() {
    super.initState();
    _date = _dayOf(DateTime.now());
    _cubit.load(widget.group.id, _date);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  bool get _dirty {
    final s = _cubit.state;
    return s is AttendanceSheetLoaded && s.dirty;
  }

  Future<bool> _confirmDiscard() => confirmDialog(
    context,
    title: 'تغييرات غير محفوظة',
    message: 'لم تحفظ الحضور بعد. سيتم تجاهل التغييرات، هل تريد المتابعة؟',
    confirmLabel: 'متابعة',
  );

  Future<void> _setDate(DateTime d) async {
    final day = _dayOf(d);
    if (day == _date || day.isAfter(_dayOf(DateTime.now()))) return;
    if (_dirty && !await _confirmDiscard()) return;
    if (!mounted) return;
    setState(() => _date = day);
    _cubit.load(widget.group.id, day);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 1),
      lastDate: _dayOf(now),
    );
    if (d != null) await _setDate(d);
  }

  Future<void> _save() async {
    final error = await _cubit.save();
    if (!mounted) return;
    showSnack(context, error ?? 'تم حفظ الحضور', error: error != null);
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final isToday = _date == _dayOf(DateTime.now());
    final scheduled = group.days.contains(_date.weekday % 7);

    return BlocProvider.value(
      value: _cubit,
      child: BlocBuilder<AttendanceSheetCubit, AttendanceSheetState>(
        builder: (context, state) {
          final loaded = state is AttendanceSheetLoaded ? state : null;

          return PopScope(
            canPop: !(loaded?.dirty ?? false),
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              if (await _confirmDiscard() && context.mounted) context.pop();
            },
            child: Scaffold(
              appBar: AppBar(title: Text(group.name)),
              bottomNavigationBar: (loaded == null || loaded.entries.isEmpty)
                  ? null
                  : _SaveBar(
                changes: loaded.changesCount,
                busy: loaded.busy,
                onSave: _save,
              ),
              body: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: _DateBar(
                      date: _date,
                      canGoNext: !isToday,
                      onPrevious: () =>
                          _setDate(_date.subtract(const Duration(days: 1))),
                      onNext: () => _setDate(_date.add(const Duration(days: 1))),
                      onPick: _pickDate,
                    ),
                  ),
                  if (!scheduled)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              size: 16, color: AppColors.warning),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'هذا اليوم ليس من أيام المجموعة (${formatDays(group.days)})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: switch (state) {
                      AttendanceSheetLoading() =>
                      const Center(child: CircularProgressIndicator()),
                      AttendanceSheetError(:final message) => ErrorView(
                        message: message,
                        onRetry: () => _cubit.load(group.id, _date),
                      ),
                      AttendanceSheetLoaded() => state.entries.isEmpty
                          ? const EmptyState(
                        icon: Icons.people_outline,
                        title: 'لا يوجد طلاب في هذه المجموعة في هذا التاريخ',
                      )
                          : _Sheet(state: state),
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DateBar extends StatelessWidget {
  final DateTime date;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPick;

  const _DateBar({
    required this.date,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Row(
        children: [
          IconButton(
            tooltip: 'اليوم السابق',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_right),
          ),
          Expanded(
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_today_outlined, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      '${weekdayNames[date.weekday % 7]}  ${formatDate(date)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'اليوم التالي',
            onPressed: canGoNext ? onNext : null,
            icon: const Icon(Icons.chevron_left),
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  final AttendanceSheetLoaded state;
  const _Sheet({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceSheetCubit>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in AttendanceStatus.values)
                      StatusChip(
                        label: '${s.label} ${state.countOf(s)}',
                        color: attendanceColor(s),
                      ),
                    if (state.unmarkedCount > 0)
                      StatusChip(
                        label: 'بدون تسجيل ${state.unmarkedCount}',
                        color: Theme.of(context).hintColor,
                      ),
                  ],
                ),
              ),
              if (state.unmarkedCount > 0)
                TextButton(
                  onPressed: state.busy ? null : cubit.markUnmarkedPresent,
                  child: const Text('الباقي حاضر'),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: state.entries.length,
            itemBuilder: (context, i) {
              final e = state.entries[i];
              final current = state.marks[e.studentId];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InitialAvatar(name: e.fullName, radius: 16),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              e.fullName,
                              style:
                              const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          for (var k = 0;
                          k < AttendanceStatus.values.length;
                          k++) ...[
                            if (k > 0) const SizedBox(width: 8),
                            Expanded(
                              child: _StatusButton(
                                status: AttendanceStatus.values[k],
                                selected: current == AttendanceStatus.values[k],
                                onTap: state.busy
                                    ? null
                                    : () => cubit.mark(
                                  e.studentId,
                                  AttendanceStatus.values[k],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  final AttendanceStatus status;
  final bool selected;
  final VoidCallback? onTap;

  const _StatusButton({
    required this.status,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = attendanceColor(status);
    final fg = selected ? Colors.white : color;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 42,
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: color.withValues(alpha: selected ? 1 : 0.35),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(attendanceIcon(status), size: 18, color: fg),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  final int changes;
  final bool busy;
  final VoidCallback onSave;

  const _SaveBar({
    required this.changes,
    required this.busy,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: (changes == 0 || busy) ? null : onSave,
            child: busy
                ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
                : Text(changes == 0 ? 'لا توجد تغييرات' : 'حفظ الحضور ($changes)'),
          ),
        ),
      ),
    );
  }
}