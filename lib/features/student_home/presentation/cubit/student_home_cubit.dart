import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../memorization/domain/entities/memorization_entities.dart';
import '../../../memorization/domain/usecases/memorization_usecases.dart';
import '../../domain/entities/student_overview.dart';
import '../../domain/usecases/student_home_usecases.dart';

sealed class StudentHomeState extends Equatable {
  const StudentHomeState();

  @override
  List<Object?> get props => [];
}

class StudentHomeLoading extends StudentHomeState {
  const StudentHomeLoading();
}

class StudentHomeError extends StudentHomeState {
  final String message;
  const StudentHomeError(this.message);

  @override
  List<Object?> get props => [message];
}

class StudentHomeLoaded extends StudentHomeState {
  final MyStudent student;
  final List<Assignment> assignments;
  final List<RecitationSession> sessions; // newest first
  final StudentProgress progress;

  const StudentHomeLoaded({
    required this.student,
    required this.assignments,
    required this.sessions,
    required this.progress,
  });

  RecitationSession? get lastEvaluated =>
      sessions.where((s) => s.evaluation != null).firstOrNull;

  @override
  List<Object?> get props => [student, assignments, sessions, progress];
}

class StudentHomeCubit extends Cubit<StudentHomeState> {
  final GetMyStudent _getMe;
  final GetPendingAssignments _getAssignments;
  final GetStudentSessions _getSessions;
  final GetStudentProgress _getProgress;

  StudentHomeCubit({
    required GetMyStudent getMe,
    required GetPendingAssignments getAssignments,
    required GetStudentSessions getSessions,
    required GetStudentProgress getProgress,
  })  : _getMe = getMe,
        _getAssignments = getAssignments,
        _getSessions = getSessions,
        _getProgress = getProgress,
        super(const StudentHomeLoading());

  /// silent = keep the current data on screen while refreshing.
  Future<void> load({bool silent = false}) async {
    final keep = silent && state is StudentHomeLoaded;
    if (!keep) emit(const StudentHomeLoading());

    final me = await _getMe(const NoParams());
    final student = me.match<MyStudent?>((_) => null, (s) => s);
    if (student == null) {
      if (!keep) emit(StudentHomeError(me.match((f) => f.message, (_) => '')));
      return;
    }

    final (a, s, p) = await (
    _getAssignments(student.id),
    _getSessions(student.id),
    _getProgress(student.id),
    ).wait;

    final error = a.match<String?>((f) => f.message, (_) => null) ??
        s.match<String?>((f) => f.message, (_) => null) ??
        p.match<String?>((f) => f.message, (_) => null);
    if (error != null) {
      if (!keep) emit(StudentHomeError(error));
      return;
    }

    emit(StudentHomeLoaded(
      student: student,
      assignments: a.getOrElse((_) => const []),
      sessions: s.getOrElse((_) => const []),
      progress: p.getOrElse(
            (_) => const StudentProgress(sessionsCount: 0, ayahsMemorized: 0),
      ),
    ));
  }
}