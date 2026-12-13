import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../domain/entities/memorization_entities.dart';
import '../widgets/memo_widgets.dart';

class SessionDetailsPage extends StatelessWidget {
  final RecitationSession session;
  const SessionDetailsPage({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final s = session;
    final e = s.evaluation;
    final scores = e == null
        ? const <(String, int?)>[]
        : [
      ('جودة الحفظ', e.quality),
      ('أحكام التجويد', e.tajweed),
      ('مخارج الحروف والنطق', e.pronunciation),
      ('الطلاقة وعدم التوقف', e.fluency),
      ('الالتزام بالمراجعة', e.revision),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل التسميع')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'الجلسة',
            child: Column(
              children: [
                MemoInfoRow('التاريخ', formatDate(s.date)),
                MemoInfoRow('النوع', s.type.label),
                MemoInfoRow('المقطع', s.rangeLabel),
                MemoInfoRow('الحالة', s.status.label),
                MemoInfoRow('عدد الأخطاء', '${s.errorsCount}'),
                MemoInfoRow('ملاحظات', s.notes ?? '-'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (e == null)
            const SectionCard(
              title: 'التقييم',
              child: Text('لا يوجد تقييم لهذه الجلسة'),
            )
          else
            SectionCard(
              title: 'التقييم',
              trailing: StatusChip(
                label: e.overallRating.label,
                color: ratingColor(e.overallRating),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (e.hasScores)
                    for (final (label, value) in scores)
                      if (value != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(label)),
                                  Text('$value / 10'),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: value / 10,
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ),
                        ),
                  MemoInfoRow('ملاحظات', e.notes ?? '-'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}