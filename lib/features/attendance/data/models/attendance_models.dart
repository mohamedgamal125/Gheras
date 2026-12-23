import '../../domain/entities/attendance_entities.dart';

class SheetEntryModel extends SheetEntry {
  const SheetEntryModel({
    required super.studentId,
    required super.fullName,
    super.status,
  });

  factory SheetEntryModel.fromJson(Map<String, dynamic> j) {
    final s = j['status'] as String?;
    return SheetEntryModel(
      studentId: j['student_id'] as String,
      fullName: j['full_name'] as String,
      status: s == null ? null : AttendanceStatus.fromDb(s),
    );
  }
}

class AttendanceRecordModel extends AttendanceRecord {
  const AttendanceRecordModel({
    required super.id,
    required super.date,
    required super.status,
    super.groupName,
  });

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> j) {
    // The group can be null (deleted, or hidden from a student by RLS).
    final group = j['groups'] as Map<String, dynamic>?;
    return AttendanceRecordModel(
      id: j['id'] as String,
      date: DateTime.parse(j['attendance_date'] as String),
      status: AttendanceStatus.fromDb(j['status'] as String),
      groupName: group?['name'] as String?,
    );
  }
}

class AbsenteeRowModel extends AbsenteeRow {
  const AbsenteeRowModel({
    required super.studentId,
    required super.fullName,
    super.groupName,
    required super.absentCount,
    required super.lateCount,
    required super.presentCount,
  });

  factory AbsenteeRowModel.fromJson(Map<String, dynamic> j) => AbsenteeRowModel(
    studentId: j['student_id'] as String,
    fullName: j['full_name'] as String,
    groupName: j['group_name'] as String?,
    absentCount: (j['absent_count'] as num).toInt(),
    lateCount: (j['late_count'] as num).toInt(),
    presentCount: (j['present_count'] as num).toInt(),
  );
}