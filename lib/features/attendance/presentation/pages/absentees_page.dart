import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../cubit/absentees_cubit.dart';
import '../widgets/attendance_widgets.dart';

class AbsenteesPage extends StatelessWidget {
  const AbsenteesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AbsenteesCubit>()..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AbsenteesCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('تقرير كثيري الغياب')),
      body: BlocBuilder<AbsenteesCubit, AbsenteesState>(
        builder: (context, state) {
          return Column(
            children: [
              MonthNavigator(
                month: state.month,
                canGoNext: cubit.canGoNext,
                onPrevious: cubit.previousMonth,
                onNext: cubit.nextMonth,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    const Expanded(child: Text('عدد أيام الغياب على الأقل')),
                    SegmentedButton<int>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: 2, label: Text('2')),
                        ButtonSegment(value: 3, label: Text('3')),
                        ButtonSegment(value: 4, label: Text('4')),
                        ButtonSegment(value: 5, label: Text('5')),
                      ],
                      selected: {state.minAbsences},
                      onSelectionChanged: (s) => cubit.setMin(s.first),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: switch (state) {
                  AbsenteesLoading() =>
                  const Center(child: CircularProgressIndicator()),
                  AbsenteesError(:final message) => ErrorView(
                    message: message,
                    onRetry: () => cubit.load(),
                  ),
                  AbsenteesLoaded(:final rows) => rows.isEmpty
                      ? EmptyState(
                    icon: Icons.verified_outlined,
                    title: 'لا يوجد طلاب بغياب ${state.minAbsences} أيام أو أكثر',
                    subtitle: 'في هذا الشهر',
                  )
                      : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: rows.length,
                    itemBuilder: (context, i) {
                      final r = rows[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: InitialAvatar(name: r.fullName),
                          title: Text(
                            r.fullName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${r.groupName ?? 'بدون مجموعة'}\n'
                                'حضر ${r.presentCount} • تأخر ${r.lateCount}',
                          ),
                          isThreeLine: true,
                          trailing: StatusChip(
                            label: 'غياب ${r.absentCount}',
                            color: AppColors.danger,
                          ),
                          onTap: () => context.push(
                            '/sheikh/attendance/student/${r.studentId}',
                            extra: r.fullName,
                          ),
                        ),
                      );
                    },
                  ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}