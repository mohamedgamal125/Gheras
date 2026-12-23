import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../groups/domain/entities/group.dart';
import '../../../groups/presentation/cubit/groups_cubit.dart';

class AttendanceGroupsPage extends StatelessWidget {
  const AttendanceGroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GroupsCubit>()..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الحضور والغياب'),
        actions: [
          IconButton(
            tooltip: 'تقرير الغياب',
            icon: const Icon(Icons.assessment_outlined),
            onPressed: () => context.push('/sheikh/attendance/report'),
          ),
        ],
      ),
      body: BlocBuilder<GroupsCubit, GroupsState>(
        builder: (context, state) => switch (state) {
          GroupsLoading() => const Center(child: CircularProgressIndicator()),
          GroupsError(:final message) => ErrorView(
            message: message,
            onRetry: () => context.read<GroupsCubit>().load(),
          ),
          GroupsLoaded(:final groups) => _List(groups: groups),
        },
      ),
    );
  }
}

class _List extends StatelessWidget {
  final List<Group> groups;
  const _List({required this.groups});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().weekday % 7; // 0 = Sunday ... 6 = Saturday
    final items = groups.where((g) => g.isActive).toList()
      ..sort((a, b) {
        final at = a.days.contains(today) ? 0 : 1;
        final bt = b.days.contains(today) ? 0 : 1;
        return at != bt ? at.compareTo(bt) : a.startMinutes.compareTo(b.startMinutes);
      });

    if (items.isEmpty) {
      return const EmptyState(
        icon: Icons.groups_2_outlined,
        title: 'لا توجد مجموعات نشطة',
        subtitle: 'أنشئ مجموعة من تبويب المجموعات أولًا',
      );
    }

    final scheme = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: () => context.read<GroupsCubit>().load(silent: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: items.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'اختر المجموعة لتسجيل الحضور',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }
          final g = items[i - 1];
          final isToday = g.days.contains(today);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.event_available_outlined,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              title: Text(
                g.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${formatDays(g.days)} • ${formatMinutes(g.startMinutes)} • ${g.activeCount} طالب',
              ),
              trailing: isToday
                  ? StatusChip(label: 'اليوم', color: scheme.primary)
                  : const Icon(Icons.chevron_left),
              onTap: () =>
                  context.push('/sheikh/attendance/${g.id}', extra: g),
            ),
          );
        },
      ),
    );
  }
}