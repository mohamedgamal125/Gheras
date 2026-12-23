import 'package:equatable/equatable.dart';

enum AttendanceStatus {
  present('present', 'حاضر'),
  lateArrival('late', 'متأخر'),
  absent('absent', 'غائب');

  const AttendanceStatus(this.db, this.label);
  final String db;
  final String label;

  static AttendanceStatus fromDb(String v) => values.firstWhere(
        (e) => e.db == v,
    orElse: () => AttendanceStatus.present,
  );
}

/// One row of the attendance sheet: a student and his saved status (if any).
class SheetEntry extends Equatable {
  final String studentId;
  final String fullName;
  final AttendanceStatus? status;

  const SheetEntry({
    required this.studentId,
    required this.fullName,
    this.status,
  });

  @override
  List<Object?> get props => [studentId, fullName, status];
}

class AttendanceRecord extends Equatable {
  final String id;
  final DateTime date;
  final AttendanceStatus status;
  final String? groupName;

  const AttendanceRecord({
    required this.id,
    required this.date,
    required this.status,
    this.groupName,
  });

  @override
  List<Object?> get props => [id, date, status, groupName];
}

class AttendanceSummary extends Equatable {
  final int presentCount;
  final int lateCount;
  final int absentCount;

  const AttendanceSummary({
    required this.presentCount,
    required this.lateCount,
    required this.absentCount,
  });

  factory AttendanceSummary.fromRecords(List<AttendanceRecord> records) {
    int count(AttendanceStatus s) =>
        records.where((r) => r.status == s).length;
    return AttendanceSummary(
      presentCount: count(AttendanceStatus.present),
      lateCount: count(AttendanceStatus.lateArrival),
      absentCount: count(AttendanceStatus.absent),
    );
  }

  int get total => presentCount + lateCount + absentCount;

  /// Present and late both count as attended. Null when nothing is recorded.
  double? get attendanceRate =>
      total == 0 ? null : (presentCount + lateCount) / total;

  @override
  List<Object?> get props => [presentCount, lateCount, absentCount];
}

class MonthAttendance extends Equatable {
  final List<AttendanceRecord> records; // newest first
  final AttendanceSummary summary;

  const MonthAttendance({required this.records, required this.summary});

  @override
  List<Object?> get props => [records, summary];
}

class AbsenteeRow extends Equatable {
  final String studentId;
  final String fullName;
  final String? groupName;
  final int absentCount;
  final int lateCount;
  final int presentCount;

  const AbsenteeRow({
    required this.studentId,
    required this.fullName,
    this.groupName,
    required this.absentCount,
    required this.lateCount,
    required this.presentCount,
  });

  @override
  List<Object?> get props =>
      [studentId, fullName, groupName, absentCount, lateCount, presentCount];
}