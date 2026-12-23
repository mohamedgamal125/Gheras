import 'package:equatable/equatable.dart';

import 'attendance_entities.dart';

class SheetParams extends Equatable {
  final String groupId;
  final DateTime date;
  const SheetParams({required this.groupId, required this.date});

  @override
  List<Object?> get props => [groupId, date];
}

class SaveAttendanceParams extends Equatable {
  final String groupId;
  final DateTime date;

  /// studentId -> status. Only the rows that should be written.
  final Map<String, AttendanceStatus> marks;

  const SaveAttendanceParams({
    required this.groupId,
    required this.date,
    required this.marks,
  });

  @override
  List<Object?> get props => [groupId, date, marks];
}

class StudentMonthParams extends Equatable {
  final String studentId;
  final DateTime month; // any day inside the month
  const StudentMonthParams({required this.studentId, required this.month});

  @override
  List<Object?> get props => [studentId, month];
}

class AbsenteesParams extends Equatable {
  final DateTime from;
  final DateTime to;
  final int minAbsences;
  const AbsenteesParams({
    required this.from,
    required this.to,
    required this.minAbsences,
  });

  @override
  List<Object?> get props => [from, to, minAbsences];
}