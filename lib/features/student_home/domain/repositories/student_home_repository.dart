import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/student_overview.dart';

abstract class StudentHomeRepository {
  Future<Either<Failure, MyStudent>> getMyStudent();
  Future<Either<Failure, StudentProgress>> getProgress(String studentId);
}