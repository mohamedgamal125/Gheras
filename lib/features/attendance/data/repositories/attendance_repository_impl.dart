import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/attendance_entities.dart';
import '../../domain/entities/attendance_params.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource _ds;
  AttendanceRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, List<SheetEntry>>> getSheet(SheetParams params) =>
      guardCall<List<SheetEntry>>(
            () => _ds.fetchSheet(params.groupId, params.date),
      );

  @override
  Future<Either<Failure, Unit>> saveAttendance(SaveAttendanceParams params) =>
      guardCall(() async {
        await _ds.save(params.groupId, params.date, params.marks);
        return unit;
      });

  @override
  Future<Either<Failure, MonthAttendance>> getStudentMonth(
      StudentMonthParams params,
      ) =>
      guardCall<MonthAttendance>(() async {
        final from = DateTime(params.month.year, params.month.month, 1);
        final to = DateTime(params.month.year, params.month.month + 1, 0);
        final records = await _ds.fetchRange(params.studentId, from, to);
        return MonthAttendance(
          records: records,
          summary: AttendanceSummary.fromRecords(records),
        );
      });

  @override
  Future<Either<Failure, List<AbsenteeRow>>> getAbsentees(
      AbsenteesParams params,
      ) =>
      guardCall<List<AbsenteeRow>>(
            () => _ds.fetchAbsentees(params.from, params.to, params.minAbsences),
      );
}