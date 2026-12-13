import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/student.dart';
import '../../domain/entities/student_params.dart';
import '../../domain/repositories/students_repository.dart';
import '../datasources/students_remote_datasource.dart';

class StudentsRepositoryImpl implements StudentsRepository {
  final StudentsRemoteDataSource _ds;
  StudentsRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, List<Student>>> getStudents() =>
      guardCall<List<Student>>(() => _ds.fetchAll());

  @override
  Future<Either<Failure, Student>> getStudent(String id) =>
      guardCall<Student>(() => _ds.fetchOne(id));

  @override
  Future<Either<Failure, Unit>> createStudent(CreateStudentParams params) =>
      guardCall(() async {
        await _ds.create(params);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> updateStudent(UpdateStudentParams params) =>
      guardCall(() async {
        await _ds.update(params);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setActive(SetActiveParams params) =>
      guardCall(() async {
        await _ds.setActive(params);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> resetPassword(ResetPasswordParams params) =>
      guardCall(() async {
        await _ds.resetPassword(params);
        return unit;
      });
}