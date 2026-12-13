import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/student_overview.dart';
import '../repositories/student_home_repository.dart';

class GetMyStudent implements UseCase<MyStudent, NoParams> {
  final StudentHomeRepository _repo;
  const GetMyStudent(this._repo);

  @override
  Future<Either<Failure, MyStudent>> call(NoParams params) =>
      _repo.getMyStudent();
}

class GetStudentProgress implements UseCase<StudentProgress, String> {
  final StudentHomeRepository _repo;
  const GetStudentProgress(this._repo);

  @override
  Future<Either<Failure, StudentProgress>> call(String studentId) =>
      _repo.getProgress(studentId);
}