import 'package:flutter/material.dart';

import '../widgets/attendance_history_view.dart';

class AttendanceStudentPage extends StatelessWidget {
  final String studentId;
  final String? name;
  const AttendanceStudentPage({super.key, required this.studentId, this.name});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name == null ? 'سجل الحضور' : 'حضور $name')),
      body: AttendanceHistoryView(studentId: studentId),
    );
  }
}