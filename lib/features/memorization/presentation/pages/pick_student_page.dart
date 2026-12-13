import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../students/presentation/cubit/students_cubit.dart';
import '../../../students/presentation/cubit/students_state.dart';

class PickStudentPage extends StatelessWidget {
  const PickStudentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<StudentsCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('اختر الطالب')),
        body: BlocBuilder<StudentsCubit, StudentsState>(
          builder: (context, state) => switch (state) {
            StudentsLoading() =>
            const Center(child: CircularProgressIndicator()),
            StudentsError(:final message) => ErrorView(
              message: message,
              onRetry: () => context.read<StudentsCubit>().load(),
            ),
            StudentsLoaded() => _List(state: state),
          },
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  final StudentsLoaded state;
  const _List({required this.state});

  @override
  Widget build(BuildContext context) {
    final items = state.visible;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: context.read<StudentsCubit>().search,
            decoration: const InputDecoration(
              hintText: 'بحث بالاسم',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const EmptyState(
            icon: Icons.people_outline,
            title: 'لا يوجد طلاب نشطون',
          )
              : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final s = items[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: InitialAvatar(name: s.fullName),
                  title: Text(
                    s.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(s.groupName ?? 'بدون مجموعة'),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () =>
                      context.push('/sheikh/recite/${s.id}', extra: s),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}