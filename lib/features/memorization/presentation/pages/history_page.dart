import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../students/domain/entities/student.dart';
import '../cubit/history_cubit.dart';
import '../widgets/memo_widgets.dart';

class HistoryPage extends StatelessWidget {
  final Student student;
  const HistoryPage({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HistoryCubit>()..load(student.id),
      child: Scaffold(
        appBar: AppBar(title: const Text('سجل التسميع')),
        body: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) => switch (state) {
            HistoryLoading() =>
            const Center(child: CircularProgressIndicator()),
            HistoryError(:final message) => ErrorView(
              message: message,
              onRetry: () => context.read<HistoryCubit>().load(student.id),
            ),
            HistoryLoaded(:final sessions) => sessions.isEmpty
                ? const EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'لا توجد جلسات تسميع بعد',
            )
                : RefreshIndicator(
              onRefresh: () =>
                  context.read<HistoryCubit>().load(student.id),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: sessions.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        student.fullName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    );
                  }
                  final s = sessions[i - 1];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => context.push(
                        '/sheikh/history/${student.id}/session',
                        extra: s,
                      ),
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
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusChip(
                                  label: s.status.label,
                                  color: statusColor(s.status),
                                ),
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
                                    label:
                                    s.evaluation!.overallRating.label,
                                    color: ratingColor(
                                        s.evaluation!.overallRating),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          },
        ),
      ),
    );
  }
}