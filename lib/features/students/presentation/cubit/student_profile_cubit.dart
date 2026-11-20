import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/student.dart';
import '../../domain/entities/student_params.dart';
import '../../domain/usecases/students_usecases.dart';

sealed class StudentProfileState extends Equatable {
  const StudentProfileState();

  @override
  List<Object?> get props => [];
}

class StudentProfileLoading extends StudentProfileState {
  const StudentProfileLoading();
}

class StudentProfileError extends StudentProfileState {
  final String message;
  const StudentProfileError(this.message);

  @override
  List<Object?> get props => [message];
}

class StudentProfileLoaded extends StudentProfileState {
  final Student student;
  final bool busy;
  const StudentProfileLoaded(this.student, {this.busy = false});

  @override
  List<Object?> get props => [student, busy];
}

class StudentProfileCubit extends Cubit<StudentProfileState> {
  final GetStudent _getStudent;
  final SetStudentActive _setActive;
  final ResetStudentPassword _resetPassword;

  StudentProfileCubit({
    required GetStudent getStudent,
    required SetStudentActive setActive,
    required ResetStudentPassword resetPassword,
  })  : _getStudent = getStudent,
        _setActive = setActive,
        _resetPassword = resetPassword,
        super(const StudentProfileLoading());

  Future<void> load(String id, {bool silent = false}) async {
    final previous = state;
    if (!silent || previous is! StudentProfileLoaded) {
      emit(const StudentProfileLoading());
    }
    final r = await _getStudent(id);
    r.match(
          (f) => emit(
        silent && previous is StudentProfileLoaded
            ? StudentProfileLoaded(previous.student)
            : StudentProfileError(f.message),
      ),
          (s) => emit(StudentProfileLoaded(s)),
    );
  }

  /// Returns an error message, or null on success.
  Future<String?> toggleActive() async {
    final s = state;
    if (s is! StudentProfileLoaded || s.busy) return null;
    emit(StudentProfileLoaded(s.student, busy: true));
    final r = await _setActive(SetActiveParams(s.student.id, !s.student.isActive));
    final error = r.match((f) => f.message, (_) => null);
    await load(s.student.id, silent: true);
    return error;
  }

  /// Returns an error message, or null on success.
  Future<String?> resetPassword(String newPassword) async {
    final s = state;
    if (s is! StudentProfileLoaded || s.busy) return null;
    emit(StudentProfileLoaded(s.student, busy: true));
    final r = await _resetPassword(ResetPasswordParams(s.student.id, newPassword));
    final error = r.match((f) => f.message, (_) => null);
    emit(StudentProfileLoaded(s.student));
    return error;
  }
}