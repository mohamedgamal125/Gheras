import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../cubit/assignments_cubit.dart';
import 'memo_widgets.dart';

class AssignmentsCard extends StatelessWidget {
  final String studentId;
  const AssignmentsCard({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssignmentsCubit, AssignmentsState>(
      builder: (context, state) {
        return SectionCard(
          title: 'التكليف الحالي',
          child: switch (state) {
            AssignmentsLoading() => const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
            AssignmentsError(:final message) => Column(
              children: [
                Text(message),
                TextButton(
                  onPressed: () =>
                      context.read<AssignmentsCubit>().load(studentId),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
            AssignmentsLoaded(:final items) => items.isEmpty
                ? const Text('لا يوجد تكليف حالي')
                : Column(
              children: [
                for (final a in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusChip(
                          label: a.type.label,
                          color: typeColor(a.type),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.rangeLabel,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              if (a.dueDate != null)
                                Text(
                                  'الموعد: ${formatDate(a.dueDate!)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                              if (a.notes != null) Text(a.notes!),
                            ],
                          ),
                        ),
                      ],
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