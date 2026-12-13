import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common.dart';
import '../cubit/groups_cubit.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GroupsCubit>()..load(),
      child: const _GroupsView(),
    );
  }
}

Future<void> _openAndRefresh(BuildContext context, String location) async {
  await context.push(location);
  if (context.mounted) context.read<GroupsCubit>().load(silent: true);
}

class _GroupsView extends StatelessWidget {
  const _GroupsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المجموعات')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAndRefresh(context, '/sheikh/groups/new'),
        icon: const Icon(Icons.group_add),
        label: const Text('إضافة مجموعة'),
      ),
      body: BlocBuilder<GroupsCubit, GroupsState>(
        builder: (context, state) => switch (state) {
          GroupsLoading() => const Center(child: CircularProgressIndicator()),
          GroupsError(:final message) => ErrorView(
            message: message,
            onRetry: () => context.read<GroupsCubit>().load(),
          ),
          GroupsLoaded(:final groups) => RefreshIndicator(
            onRefresh: () => context.read<GroupsCubit>().load(silent: true),
            child: groups.isEmpty
                ? ListView(
              children: const [
                SizedBox(height: 120),
                Center(child: Text('لا توجد مجموعات بعد')),
              ],
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: groups.length,
              itemBuilder: (context, i) {
                final g = groups[i];
                final scheme = Theme.of(context).colorScheme;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.groups_2_outlined,
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    title: Text(
                      g.name,
                      style:
                      const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${formatDays(g.days)} • ${formatMinutes(g.startMinutes)}\n'
                          '${g.activeCount} طالب',
                    ),
                    isThreeLine: true,
                    trailing: g.isActive
                        ? const Icon(Icons.chevron_left)
                        : StatusChip(
                      label: 'موقوفة',
                      color: scheme.error,
                    ),
                    onTap: () => _openAndRefresh(
                        context, '/sheikh/groups/${g.id}'),
                  ),
                );
              },
            ),
          ),
        },
      ),
    );
  }
}