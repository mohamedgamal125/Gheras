import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/attendance_entities.dart';
import '../models/attendance_models.dart';

abstract class AttendanceRemoteDataSource {
  Future<List<SheetEntryModel>> fetchSheet(String groupId, DateTime date);
  Future<void> save(
      String groupId,
      DateTime date,
      Map<String, AttendanceStatus> marks,
      );
  Future<List<AttendanceRecordModel>> fetchRange(
      String studentId,
      DateTime from,
      DateTime to,
      );
  Future<List<AbsenteeRowModel>> fetchAbsentees(
      DateTime from,
      DateTime to,
      int minAbsences,
      );
}

class AttendanceRemoteDataSourceImpl implements AttendanceRemoteDataSource {
  final SupabaseClient _client;
  AttendanceRemoteDataSourceImpl(this._client);

  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Future<List<SheetEntryModel>> fetchSheet(String groupId, DateTime date) async {
    final res = await _client.rpc('attendance_sheet', params: {
      'p_group_id': groupId,
      'p_date': _date(date),
    });
    return (res as List)
        .map((e) => SheetEntryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(
      String groupId,
      DateTime date,
      Map<String, AttendanceStatus> marks,
      ) async {
    await _client.rpc('save_attendance', params: {
      'p_group_id': groupId,
      'p_date': _date(date),
      'p_records': [
        for (final e in marks.entries)
          {'student_id': e.key, 'status': e.value.db},
      ],
    });
  }

  @override
  Future<List<AttendanceRecordModel>> fetchRange(
      String studentId,
      DateTime from,
      DateTime to,
      ) async {
    final rows = await _client
        .from('attendance')
        .select('id, attendance_date, status, groups(name)')
        .eq('student_id', studentId)
        .gte('attendance_date', _date(from))
        .lte('attendance_date', _date(to))
        .order('attendance_date', ascending: false);
    return rows.map(AttendanceRecordModel.fromJson).toList();
  }

  @override
  Future<List<AbsenteeRowModel>> fetchAbsentees(
      DateTime from,
      DateTime to,
      int minAbsences,
      ) async {
    final res = await _client.rpc('absentees_report', params: {
      'p_from': _date(from),
      'p_to': _date(to),
      'p_min_absences': minAbsences,
    });
    return (res as List)
        .map((e) => AbsenteeRowModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}