import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/student.dart';
import '../entities/student_params.dart';
import '../repositories/students_repository.dart';

class GetStudents implements UseCase<List<Student>, NoParams> {
  final StudentsRepository _repo;
  const GetStudents(this._repo);

  @override
  Future<Either<Failure, List<Student>>> call(NoParams params) =>
      _repo.getStudents();
}

class GetStudent implements UseCase<Student, String> {
  final StudentsRepository _repo;
  const GetStudent(this._repo);

  @override
  Future<Either<Failure, Student>> call(String id) => _repo.getStudent(id);
}

class CreateStudent implements UseCase<Unit, CreateStudentParams> {
  final StudentsRepository _repo;
  const CreateStudent(this._repo);

  @override
  Future<Either<Failure, Unit>> call(CreateStudentParams params) =>
      _repo.createStudent(params);
}

class UpdateStudent implements UseCase<Unit, UpdateStudentParams> {
  final StudentsRepository _repo;
  const UpdateStudent(this._repo);

  @override
  Future<Either<Failure, Unit>> call(UpdateStudentParams params) =>
      _repo.updateStudent(params);
}

class SetStudentActive implements UseCase<Unit, SetActiveParams> {
  final StudentsRepository _repo;
  const SetStudentActive(this._repo);

  @override
  Future<Either<Failure, Unit>> call(SetActiveParams params) =>
      _repo.setActive(params);
}

class ResetStudentPassword implements UseCase<Unit, ResetPasswordParams> {
  final StudentsRepository _repo;
  const ResetStudentPassword(this._repo);

  @override
  Future<Either<Failure, Unit>> call(ResetPasswordParams params) =>
      _repo.resetPassword(params);
}