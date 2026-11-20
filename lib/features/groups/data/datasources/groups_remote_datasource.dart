import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/group.dart';
import '../models/group_model.dart';

abstract class GroupsRemoteDataSource {
  Future<List<GroupModel>> fetchAll();
  Future<GroupModel> fetchOne(String id);
  Future<List<GroupMember>> fetchMembers(String groupId);
  Future<void> save(SaveGroupParams p);
  Future<void> assign(AssignStudentParams p);
}

class GroupsRemoteDataSourceImpl implements GroupsRemoteDataSource {
  final SupabaseClient _client;
  GroupsRemoteDataSourceImpl(this._client);

  static const _select = '*, group_students(left_at)';

  static String _time(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m:00';
  }

  @override
  Future<List<GroupModel>> fetchAll() async {
    final rows = await _client
        .from('groups')
        .select(_select)
        .isFilter('group_students.left_at', null)
        .order('name');
    return rows.map(GroupModel.fromJson).toList();
  }

  @override
  Future<GroupModel> fetchOne(String id) async {
    final row = await _client
        .from('groups')
        .select(_select)
        .eq('id', id)
        .isFilter('group_students.left_at', null)
        .single();
    return GroupModel.fromJson(row);
  }

  @override
  Future<List<GroupMember>> fetchMembers(String groupId) async {
    final rows = await _client
        .from('group_students')
        .select('student_id, students(full_name, phone)')
        .eq('group_id', groupId)
        .isFilter('left_at', null);

    final members = rows.map((r) {
      final s = r['students'] as Map<String, dynamic>;
      return GroupMember(
        studentId: r['student_id'] as String,
        fullName: s['full_name'] as String,
        phone: s['phone'] as String?,
      );
    }).toList()
      ..sort((a, b) => a.fullName.compareTo(b.fullName));
    return members;
  }

  @override
  Future<void> save(SaveGroupParams p) async {
    final body = {
      'name': p.name,
      'days': p.days,
      'start_time': _time(p.startMinutes),
      'default_fee': p.defaultFee,
      'is_active': p.isActive,
    };
    if (p.id == null) {
      await _client.from('groups').insert(body);
    } else {
      await _client.from('groups').update(body).eq('id', p.id!);
    }
  }

  @override
  Future<void> assign(AssignStudentParams p) async {
    await _client.rpc('assign_student_group', params: {
      'p_student_id': p.studentId,
      'p_group_id': p.groupId,
    });
  }
}