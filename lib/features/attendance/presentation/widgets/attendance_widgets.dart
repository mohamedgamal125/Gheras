import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/attendance_entities.dart';

Color attendanceColor(AttendanceStatus s) => switch (s) {
  AttendanceStatus.present => AppColors.success,
  AttendanceStatus.lateArrival => AppColors.warning,
  AttendanceStatus.absent => AppColors.danger,
};

IconData attendanceIcon(AttendanceStatus s) => switch (s) {
  AttendanceStatus.present => Icons.check_circle_outline,
  AttendanceStatus.lateArrival => Icons.schedule,
  AttendanceStatus.absent => Icons.cancel_outlined,
};

/// Month selector. In RTL the first child sits on the right,
/// so "previous" is the right-hand button.
class MonthNavigator extends StatelessWidget {
  final DateTime month;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MonthNavigator({
    super.key,
    required this.month,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'الشهر السابق',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_right),
          ),
          Expanded(
            child: Text(
              monthLabel(month),
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'الشهر التالي',
            onPressed: canGoNext ? onNext : null,
            icon: const Icon(Icons.chevron_left),
          ),
        ],
      ),
    );
  }
}

class AttendanceStat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const AttendanceStat({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: Theme.of(context).hintColor)),
      ],
    );
  }
}

class AttendanceSummaryCard extends StatelessWidget {
  final AttendanceSummary summary;
  const AttendanceSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final rate = summary.attendanceRate;
    return SectionCard(
      title: 'ملخص الشهر',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: AttendanceStat(
                  label: 'حاضر',
                  value: summary.presentCount,
                  color: attendanceColor(AttendanceStatus.present),
                ),
              ),
              Expanded(
                child: AttendanceStat(
                  label: 'متأخر',
                  value: summary.lateCount,
                  color: attendanceColor(AttendanceStatus.lateArrival),
                ),
              ),
              Expanded(
                child: AttendanceStat(
                  label: 'غائب',
                  value: summary.absentCount,
                  color: attendanceColor(AttendanceStatus.absent),
                ),
              ),
            ],
          ),
          if (rate != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: rate, minHeight: 10),
            ),
            const SizedBox(height: 6),
            Text(
              'نسبة الحضور ${(rate * 100).round()}% (المتأخر يُحتسب حضورًا)',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}