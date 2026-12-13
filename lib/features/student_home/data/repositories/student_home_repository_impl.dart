import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/student_overview.dart';
import '../../domain/repositories/student_home_repository.dart';
import '../datasources/student_home_remote_datasource.dart';
import '../models/student_home_models.dart';

class StudentHomeRepositoryImpl implements StudentHomeRepository {
  final StudentHomeRemoteDataSource _ds;
  StudentHomeRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, MyStudent>> getMyStudent() async {
    final r = await guardCall<MyStudentModel?>(() => _ds.fetchMe());
    return r.flatMap((m) {
      if (m == null) {
        return const Left<Failure, MyStudent>(
          NotFoundFailure('حسابك غير مرتبط ببيانات طالب، تواصل مع الشيخ'),
        );
      }
      return Right<Failure, MyStudent>(m);
    });
  }

  @override
  Future<Either<Failure, StudentProgress>> getProgress(String studentId) =>
      guardCall<StudentProgress>(() => _ds.fetchProgress(studentId));
}