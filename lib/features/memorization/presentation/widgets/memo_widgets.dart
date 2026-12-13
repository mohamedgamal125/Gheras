import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/memorization_enums.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/memorization_entities.dart';
Color ratingColor(OverallRating r) => switch (r) {
  OverallRating.excellent => AppColors.success,
  OverallRating.veryGood => AppColors.emerald500,
  OverallRating.good => AppColors.warning,
  OverallRating.needsImprovement => AppColors.danger,
};

Color statusColor(SessionStatus s) => switch (s) {
  SessionStatus.done => AppColors.emerald500,
  SessionStatus.notDone => AppColors.danger,
  SessionStatus.needsRepeat => AppColors.warning,
  SessionStatus.mastered => AppColors.gold600,
};

Color typeColor(SessionType t) =>
    t == SessionType.newMemo ? AppColors.gold600 : AppColors.emerald500;

class MemoInfoRow extends StatelessWidget {
  final String label;
  final String value;
  const MemoInfoRow(this.label, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: TextStyle(color: Theme.of(context).hintColor)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
class SessionCard extends StatelessWidget {
  final RecitationSession session;
  final VoidCallback onTap;
  const SessionCard({super.key, required this.session, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final s = session;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.rangeLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusChip(label: s.status.label, color: statusColor(s.status)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${formatDate(s.date)} • ${s.type.label}'
                          '${s.errorsCount > 0 ? ' • أخطاء: ${s.errorsCount}' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                  ),
                  if (s.evaluation != null)
                    StatusChip(
                      label: s.evaluation!.overallRating.label,
                      color: ratingColor(s.evaluation!.overallRating),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}