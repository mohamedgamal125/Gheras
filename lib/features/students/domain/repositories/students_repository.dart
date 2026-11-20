import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/student.dart';
import '../entities/student_params.dart';

abstract class StudentsRepository {
  Future<Either<Failure, List<Student>>> getStudents();
  Future<Either<Failure, Student>> getStudent(String id);
  Future<Either<Failure, Unit>> createStudent(CreateStudentParams params);
  Future<Either<Failure, Unit>> updateStudent(UpdateStudentParams params);
  Future<Either<Failure, Unit>> setActive(SetActiveParams params);
  Future<Either<Failure, Unit>> resetPassword(ResetPasswordParams params);
}