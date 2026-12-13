import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/group.dart';
import '../cubit/group_details_cubit.dart';

class GroupDetailsPage extends StatelessWidget {
  final String id;
  const GroupDetailsPage({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GroupDetailsCubit>()..load(id),
      child: _DetailsView(id: id),
    );
  }
}

class _DetailsView extends StatelessWidget {
  final String id;
  const _DetailsView({required this.id});

  Future<void> _edit(BuildContext context, GroupDetailsLoaded s) async {
    await context.push('/sheikh/groups/$id/edit', extra: s.group);
    if (context.mounted) {
      context.read<GroupDetailsCubit>().load(id, silent: true);
    }
  }

  Future<void> _addStudents(BuildContext context) async {
    final cubit = context.read<GroupDetailsCubit>();
    final ids = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddStudentsSheet(future: cubit.candidates()),
    );
    if (ids == null || ids.isEmpty || !context.mounted) return;
    final error = await cubit.addStudents(ids);
    if (context.mounted) {
      showSnack(context, error ?? 'تمت الإضافة', error: error != null);
    }
  }

  Future<void> _remove(BuildContext context, GroupMember m) async {
    final ok = await confirmDialog(
      context,
      title: 'إزالة من المجموعة',
      message: 'هل تريد إزالة ${m.fullName} من هذه المجموعة؟',
      confirmLabel: 'إزالة',
    );
    if (!ok || !context.mounted) return;
    final error = await context.read<GroupDetailsCubit>().removeStudent(m.studentId);
    if (context.mounted && error != null) showSnack(context, error, error: true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GroupDetailsCubit, GroupDetailsState>(
      builder: (context, state) {
        final loaded = state is GroupDetailsLoaded ? state : null;
        return Scaffold(
          appBar: AppBar(
            title: Text(loaded?.group.name ?? 'المجموعة'),
            actions: [
              if (loaded != null)
                IconButton(
                  tooltip: 'تعديل',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: loaded.busy ? null : () => _edit(context, loaded),
                ),
            ],
          ),
          floatingActionButton: loaded == null || !loaded.group.isActive
              ? null
              : FloatingActionButton.extended(
            onPressed: loaded.busy ? null : () => _addStudents(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('إضافة طلاب'),
          ),
          body: switch (state) {
            GroupDetailsLoading() =>
            const Center(child: CircularProgressIndicator()),
            GroupDetailsError(:final message) => ErrorView(
              message: message,
              onRetry: () => context.read<GroupDetailsCubit>().load(id),
            ),
            GroupDetailsLoaded() => Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(formatDays(state.group.days)),
                            const SizedBox(height: 4),
                            Text('الموعد: ${formatMinutes(state.group.startMinutes)}'),
                            if (state.group.defaultFee != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'الاشتراك الافتراضي: ${formatMoney(state.group.defaultFee!)}',
                              ),
                            ],
                            if (!state.group.isActive) ...[
                              const SizedBox(height: 4),
                              Text(
                                'المجموعة موقوفة',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'الطلاب (${state.members.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (state.members.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('لا يوجد طلاب في هذه المجموعة')),
                      ),
                    for (final m in state.members)
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(m.fullName),
                          subtitle: m.phone == null ? null : Text(m.phone!),
                          onTap: () => context.push('/sheikh/students/${m.studentId}'),
                          trailing: IconButton(
                            tooltip: 'إزالة',
                            icon: const Icon(Icons.person_remove_outlined),
                            onPressed: state.busy ? null : () => _remove(context, m),
                          ),
                        ),
                      ),
                  ],
                ),
                if (state.busy)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x33000000),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          },
        );
      },
    );
  }
}

class _AddStudentsSheet extends StatefulWidget {
  final Future<Either<Failure, List<Student>>> future;
  const _AddStudentsSheet({required this.future});

  @override
  State<_AddStudentsSheet> createState() => _AddStudentsSheetState();
}

class _AddStudentsSheetState extends State<_AddStudentsSheet> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.75;

    return SizedBox(
      height: height,
      child: FutureBuilder<Either<Failure, List<Student>>>(
        future: widget.future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || snap.data == null) {
            return const Center(child: Text('تعذر تحميل الطلاب'));
          }
          return snap.data!.match(
                (f) => Center(child: Text(f.message)),
                (students) {
              if (students.isEmpty) {
                return const Center(child: Text('لا يوجد طلاب متاحون للإضافة'));
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'اختر الطلاب',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, i) {
                        final s = students[i];
                        return CheckboxListTile(
                          value: _selected.contains(s.id),
                          title: Text(s.fullName),
                          subtitle: s.groupName == null
                              ? null
                              : Text('حاليًا في: ${s.groupName} (سيتم نقله)'),
                          onChanged: (v) => setState(
                                () => v == true
                                ? _selected.add(s.id)
                                : _selected.remove(s.id),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      onPressed: _selected.isEmpty
                          ? null
                          : () => Navigator.pop(context, _selected.toList()),
                      child: Text('إضافة (${_selected.length})'),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}