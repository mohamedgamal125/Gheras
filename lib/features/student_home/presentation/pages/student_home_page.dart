import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../memorization/domain/entities/memorization_entities.dart';
import '../../../memorization/presentation/widgets/memo_widgets.dart';
import '../../domain/entities/student_overview.dart';
import '../cubit/student_home_cubit.dart';

class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<StudentHomeCubit, StudentHomeState>(
        builder: (context, state) => switch (state) {
          StudentHomeLoading() =>
          const Center(child: CircularProgressIndicator()),
          StudentHomeError(:final message) => SafeArea(
            child: ErrorView(
              message: message,
              onRetry: () => context.read<StudentHomeCubit>().load(),
            ),
          ),
          StudentHomeLoaded s => AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: RefreshIndicator(
              onRefresh: () =>
                  context.read<StudentHomeCubit>().load(silent: true),
              child: _Content(state: s),
            ),
          ),
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final StudentHomeLoaded state;
  const _Content({required this.state});

  @override
  Widget build(BuildContext context) {
    final st = state.student;
    final groupLine = [
      if (st.groupName != null) st.groupName!,
      if (st.groupDays.isNotEmpty) formatDays(st.groupDays),
      if (st.groupStartMinutes != null) formatMinutes(st.groupStartMinutes!),
    ].join(' • ');
    final last = state.lastEvaluated;
    final recent = state.sessions.take(3).toList();

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        BrandHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'السلام عليكم',
                style: GoogleFonts.cairo(fontSize: 13, color: AppColors.gold100),
              ),
              Text(
                st.fullName,
                style: GoogleFonts.amiri(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ivory,
                ),
              ),
              if (groupLine.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  groupLine,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AppColors.ivory.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SectionCard(
                title: 'الحفظ المطلوب',
                child: state.assignments.isEmpty
                    ? const Text('لا يوجد تكليف حاليًا، سيظهر هنا بعد التسميع القادم')
                    : Column(
                  children: [
                    for (final a in state.assignments)
                      _AssignmentTile(assignment: a),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                title: 'آخر تقييم',
                trailing: last == null
                    ? null
                    : StatusChip(
                  label: last.evaluation!.overallRating.label,
                  color: ratingColor(last.evaluation!.overallRating),
                ),
                child: last == null
                    ? const Text('لا توجد تقييمات بعد')
                    : Column(
                  children: [
                    MemoInfoRow('المقطع', last.rangeLabel),
                    MemoInfoRow('التاريخ', formatDate(last.date)),
                    MemoInfoRow('الأخطاء', '${last.errorsCount}'),
                    if (last.evaluation!.notes != null)
                      MemoInfoRow('تقييم الشيخ', last.evaluation!.notes!),
                    if (last.notes != null)
                      MemoInfoRow('ملاحظات', last.notes!),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () =>
                            context.push('/student/session', extra: last),
                        child: const Text('عرض التفاصيل'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ProgressCard(progress: state.progress),
              const SizedBox(height: 12),
              if (recent.isNotEmpty) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'آخر الجلسات',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/student/history'),
                      child: const Text('عرض الكل'),
                    ),
                  ],
                ),
                for (final s in recent)
                  SessionCard(
                    session: s,
                    onTap: () => context.push('/student/session', extra: s),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

({String label, Color color})? _dueInfo(DateTime? due) {
  if (due == null) return null;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final diff = DateTime(due.year, due.month, due.day).difference(today).inDays;
  if (diff < 0) return (label: 'متأخر ${-diff} يوم', color: AppColors.danger);
  if (diff == 0) return (label: 'اليوم', color: AppColors.warning);
  if (diff == 1) return (label: 'غدًا', color: AppColors.warning);
  return (label: formatDate(due), color: AppColors.emerald500);
}

class _AssignmentTile extends StatelessWidget {
  final Assignment assignment;
  const _AssignmentTile({required this.assignment});

  @override
  Widget build(BuildContext context) {
    final a = assignment;
    final due = _dueInfo(a.dueDate);
    final color = typeColor(a.type);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: BorderDirectional(
          start: BorderSide(color: color, width: 5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(label: a.type.label, color: color),
              const Spacer(),
              if (due != null) StatusChip(label: due.label, color: due.color),
            ],
          ),
          const SizedBox(height: 10),
          Text(a.rangeLabel, style: Theme.of(context).textTheme.headlineSmall),
          if (a.notes != null) ...[
            const SizedBox(height: 6),
            Text('ملاحظة الشيخ: ${a.notes}'),
          ],
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final StudentProgress progress;
  const _ProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
    final avg = progress.averageRating;
    final percent = (progress.fraction * 100).toStringAsFixed(1);

    return SectionCard(
      title: 'تقدمي في الحفظ',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.fraction,
              minHeight: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'حفظت ${progress.ayahsMemorized} آية من ${StudentProgress.totalAyahs} ($percent%)',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _Stat(label: 'عدد الجلسات', value: '${progress.sessionsCount}'),
              ),
              Expanded(
                child: _Stat(label: 'متوسط التقدير', value: avg?.label ?? '-'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Theme.of(context).hintColor)),
      ],
    );
  }
}