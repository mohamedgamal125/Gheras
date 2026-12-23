import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/attendance_entities.dart';
import '../entities/attendance_params.dart';

abstract class AttendanceRepository {
  Future<Either<Failure, List<SheetEntry>>> getSheet(SheetParams params);
  Future<Either<Failure, Unit>> saveAttendance(SaveAttendanceParams params);
  Future<Either<Failure, MonthAttendance>> getStudentMonth(
      StudentMonthParams params,
      );
  Future<Either<Failure, List<AbsenteeRow>>> getAbsentees(
      AbsenteesParams params,
      );
}