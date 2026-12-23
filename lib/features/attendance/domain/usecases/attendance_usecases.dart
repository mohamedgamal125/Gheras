import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/attendance_entities.dart';
import '../entities/attendance_params.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceSheet implements UseCase<List<SheetEntry>, SheetParams> {
  final AttendanceRepository _repo;
  const GetAttendanceSheet(this._repo);

  @override
  Future<Either<Failure, List<SheetEntry>>> call(SheetParams params) =>
      _repo.getSheet(params);
}

class SaveAttendance implements UseCase<Unit, SaveAttendanceParams> {
  final AttendanceRepository _repo;
  const SaveAttendance(this._repo);

  @override
  Future<Either<Failure, Unit>> call(SaveAttendanceParams params) =>
      _repo.saveAttendance(params);
}

class GetStudentMonthAttendance
    implements UseCase<MonthAttendance, StudentMonthParams> {
  final AttendanceRepository _repo;
  const GetStudentMonthAttendance(this._repo);

  @override
  Future<Either<Failure, MonthAttendance>> call(StudentMonthParams params) =>
      _repo.getStudentMonth(params);
}

class GetAbsentees implements UseCase<List<AbsenteeRow>, AbsenteesParams> {
  final AttendanceRepository _repo;
  const GetAbsentees(this._repo);

  @override
  Future<Either<Failure, List<AbsenteeRow>>> call(AbsenteesParams params) =>
      _repo.getAbsentees(params);
}