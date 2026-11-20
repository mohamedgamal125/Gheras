import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/common.dart';
import '../cubit/students_cubit.dart';
import '../cubit/students_state.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_widgets.dart';
class StudentsPage extends StatelessWidget {
  const StudentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StudentsCubit>()..load(),
      child: const _StudentsView(),
    );
  }
}

Future<void> _openAndRefresh(BuildContext context, String location) async {
  await context.push(location);
  if (context.mounted) context.read<StudentsCubit>().load(silent: true);
}

class _StudentsView extends StatelessWidget {
  const _StudentsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الطلاب')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAndRefresh(context, '/sheikh/students/new'),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('إضافة طالب'),
      ),
      body: BlocBuilder<StudentsCubit, StudentsState>(
        builder: (context, state) => switch (state) {
          StudentsLoading() =>
          const Center(child: CircularProgressIndicator()),
          StudentsError(:final message) => ErrorView(
            message: message,
            onRetry: () => context.read<StudentsCubit>().load(),
          ),
          StudentsLoaded() => _LoadedView(state: state),
        },
      ),
    );
  }
}

class _LoadedView extends StatelessWidget {
  final StudentsLoaded state;
  const _LoadedView({required this.state});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StudentsCubit>();
    final items = state.visible;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: cubit.search,
            decoration: const InputDecoration(
              hintText: 'بحث بالاسم أو الهاتف أو اسم المستخدم',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<StudentFilter>(
            segments: const [
              ButtonSegment(value: StudentFilter.active, label: Text('نشط')),
              ButtonSegment(value: StudentFilter.inactive, label: Text('موقوف')),
              ButtonSegment(value: StudentFilter.all, label: Text('الكل')),
            ],
            selected: {state.filter},
            onSelectionChanged: (s) => cubit.setFilter(s.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('العدد: ${items.length}'),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => cubit.load(silent: true),
            child: items.isEmpty
                ? ListView(
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.people_outline,
                  title: 'لا يوجد طلاب',
                  subtitle: 'اضغط "إضافة طالب" لتبدأ',
                ),
              ],
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final s = items[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: InitialAvatar(
                        name: s.fullName, active: s.isActive),
                    title: Text(
                      s.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(s.groupName ?? 'بدون مجموعة'),
                    trailing: s.isActive
                        ? const Icon(Icons.chevron_left)
                        : StatusChip(
                      label: 'موقوف',
                      color: Theme.of(context).colorScheme.error,
                    ),
                    onTap: () => _openAndRefresh(
                        context, '/sheikh/students/${s.id}'),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}