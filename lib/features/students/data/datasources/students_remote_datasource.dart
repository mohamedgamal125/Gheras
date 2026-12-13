import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/student_params.dart';
import '../models/student_model.dart';

abstract class StudentsRemoteDataSource {
  Future<List<StudentModel>> fetchAll();
  Future<StudentModel> fetchOne(String id);
  Future<void> create(CreateStudentParams p);
  Future<void> update(UpdateStudentParams p);
  Future<void> setActive(SetActiveParams p);
  Future<void> resetPassword(ResetPasswordParams p);
}

class StudentsRemoteDataSourceImpl implements StudentsRemoteDataSource {
  final SupabaseClient _client;
  StudentsRemoteDataSourceImpl(this._client);

  static const _select = '*, group_students(group_id, left_at, groups(name))';

  static String? _date(DateTime? d) =>
      d == null ? null : d.toIso8601String().substring(0, 10);

  @override
  Future<List<StudentModel>> fetchAll() async {
    final rows = await _client
        .from('students')
        .select(_select)
        .isFilter('group_students.left_at', null)
        .order('full_name');
    return rows.map(StudentModel.fromJson).toList();
  }

  @override
  Future<StudentModel> fetchOne(String id) async {
    final row = await _client
        .from('students')
        .select(_select)
        .eq('id', id)
        .isFilter('group_students.left_at', null)
        .single();
    return StudentModel.fromJson(row);
  }

  @override
  Future<void> create(CreateStudentParams p) async {
    await _client.functions.invoke('create-student', body: {
      'full_name': p.fullName,
      'username': p.username,
      'password': p.password,
      'phone': p.phone,
      'birth_date': _date(p.birthDate),
      'monthly_fee': p.monthlyFee,
      'guardian_name': p.guardianName,
      'guardian_phone': p.guardianPhone,
      'notes': p.notes,
    });
  }

  @override
  Future<void> update(UpdateStudentParams p) async {
    await _client.from('students').update({
      'full_name': p.fullName,
      'phone': p.phone,
      'birth_date': _date(p.birthDate),
      'monthly_fee': p.monthlyFee,
      'guardian_name': p.guardianName,
      'guardian_phone': p.guardianPhone,
      'notes': p.notes,
    }).eq('id', p.id);
  }

  @override
  Future<void> setActive(SetActiveParams p) async {
    await _client.rpc('set_student_active', params: {
      'p_student_id': p.studentId,
      'p_active': p.active,
    });
  }

  @override
  Future<void> resetPassword(ResetPasswordParams p) async {
    await _client.functions.invoke('reset-student-password', body: {
      'student_id': p.studentId,
      'new_password': p.newPassword,
    });
  }
}