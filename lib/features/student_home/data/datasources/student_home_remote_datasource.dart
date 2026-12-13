import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/student_home_models.dart';

abstract class StudentHomeRemoteDataSource {
  Future<MyStudentModel?> fetchMe();
  Future<StudentProgressModel> fetchProgress(String studentId);
}

class StudentHomeRemoteDataSourceImpl implements StudentHomeRemoteDataSource {
  final SupabaseClient _client;
  StudentHomeRemoteDataSourceImpl(this._client);

  @override
  Future<MyStudentModel?> fetchMe() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return null;

    final row = await _client
        .from('students')
        .select(
        'id, full_name, username, group_students(left_at, groups(name, days, start_time))')
        .eq('profile_id', uid)
        .isFilter('group_students.left_at', null)
        .maybeSingle();

    return row == null ? null : MyStudentModel.fromJson(row);
  }

  @override
  Future<StudentProgressModel> fetchProgress(String studentId) async {
    final res = await _client
        .rpc('student_progress', params: {'p_student_id': studentId});
    final list = res as List;
    if (list.isEmpty) {
      return const StudentProgressModel(sessionsCount: 0, ayahsMemorized: 0);
    }
    return StudentProgressModel.fromJson(list.first as Map<String, dynamic>);
  }
}