import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/student_params.dart';
import '../../domain/usecases/students_usecases.dart';

sealed class StudentFormState extends Equatable {
  const StudentFormState();

  @override
  List<Object?> get props => [];
}

class StudentFormIdle extends StudentFormState {
  const StudentFormIdle();
}

class StudentFormSubmitting extends StudentFormState {
  const StudentFormSubmitting();
}

class StudentFormSuccess extends StudentFormState {
  const StudentFormSuccess();
}

class StudentFormFailure extends StudentFormState {
  final String message;
  const StudentFormFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class StudentFormCubit extends Cubit<StudentFormState> {
  final CreateStudent _create;
  final UpdateStudent _update;

  StudentFormCubit({
    required CreateStudent createStudent,
    required UpdateStudent updateStudent,
  })  : _create = createStudent,
        _update = updateStudent,
        super(const StudentFormIdle());

  Future<void> create(CreateStudentParams params) async {
    emit(const StudentFormSubmitting());
    final r = await _create(params);
    r.match(
          (f) => emit(StudentFormFailure(f.message)),
          (_) => emit(const StudentFormSuccess()),
    );
  }

  Future<void> update(UpdateStudentParams params) async {
    emit(const StudentFormSubmitting());
    final r = await _update(params);
    r.match(
          (f) => emit(StudentFormFailure(f.message)),
          (_) => emit(const StudentFormSuccess()),
    );
  }
}