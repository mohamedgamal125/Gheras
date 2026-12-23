import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/common.dart';
import '../../../attendance/presentation/widgets/attendance_history_view.dart';
import '../../../memorization/domain/entities/memorization_entities.dart';
import '../../../memorization/presentation/widgets/memo_widgets.dart';
import '../cubit/student_home_cubit.dart';

class StudentHistoryPage extends StatelessWidget {
  const StudentHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('السجل'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'التسميع'),
              Tab(text: 'الحضور'),
            ],
          ),
        ),
        body: BlocBuilder<StudentHomeCubit, StudentHomeState>(
          builder: (context, state) => switch (state) {
            StudentHomeLoading() =>
            const Center(child: CircularProgressIndicator()),
            StudentHomeError(:final message) => ErrorView(
              message: message,
              onRetry: () => context.read<StudentHomeCubit>().load(),
            ),
            StudentHomeLoaded(:final sessions, :final student) => TabBarView(
              children: [
                _RecitationList(sessions: sessions),
                AttendanceHistoryView(studentId: student.id),
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _RecitationList extends StatelessWidget {
  final List<RecitationSession> sessions;
  const _RecitationList({required this.sessions});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<StudentHomeCubit>().load(silent: true),
      child: sessions.isEmpty
          ? ListView(
        children: const [
          SizedBox(height: 80),
          EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'لا توجد جلسات تسميع بعد',
          ),
        ],
      )
          : ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: sessions.length,
        itemBuilder: (context, i) => SessionCard(
          session: sessions[i],
          onTap: () => context.push('/student/session', extra: sessions[i]),
        ),
      ),
    );
  }
}