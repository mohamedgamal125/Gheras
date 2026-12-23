import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/attendance_entities.dart';
import '../cubit/attendance_history_cubit.dart';
import 'attendance_widgets.dart';

class AttendanceHistoryView extends StatelessWidget {
  final String studentId;
  const AttendanceHistoryView({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AttendanceHistoryCubit>()..load(studentId),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceHistoryCubit>();

    return BlocBuilder<AttendanceHistoryCubit, AttendanceHistoryState>(
      builder: (context, state) {
        return Column(
          children: [
            MonthNavigator(
              month: state.month,
              canGoNext: cubit.canGoNext,
              onPrevious: cubit.previousMonth,
              onNext: cubit.nextMonth,
            ),
            Expanded(
              child: switch (state) {
                AttendanceHistoryLoading() =>
                const Center(child: CircularProgressIndicator()),
                AttendanceHistoryError(:final message) =>
                    ErrorView(message: message, onRetry: cubit.reload),
                AttendanceHistoryLoaded(:final data) => RefreshIndicator(
                  onRefresh: cubit.reload,
                  child: _Content(data: data),
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  final MonthAttendance data;
  const _Content({required this.data});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        AttendanceSummaryCard(summary: data.summary),
        const SizedBox(height: 12),
        if (data.records.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: EmptyState(
              icon: Icons.event_busy_outlined,
              title: 'لا يوجد تسجيل حضور في هذا الشهر',
            ),
          )
        else
          for (final r in data.records) _RecordTile(record: r),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  final AttendanceRecord record;
  const _RecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final color = attendanceColor(record.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(attendanceIcon(record.status), color: color),
        ),
        title: Text(
          '${weekdayNames[record.date.weekday % 7]}  ${formatDate(record.date)}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: record.groupName == null ? null : Text(record.groupName!),
        trailing: StatusChip(label: record.status.label, color: color),
      ),
    );
  }
}