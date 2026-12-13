import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/save_recitation_params.dart';
import '../models/memorization_models.dart';

abstract class MemorizationRemoteDataSource {
  Future<List<SurahModel>> fetchSurahs();
  Future<List<AssignmentModel>> fetchPending(String studentId);
  Future<List<SessionModel>> fetchSessions(String studentId);
  Future<void> save(SaveRecitationParams p);
}

class MemorizationRemoteDataSourceImpl implements MemorizationRemoteDataSource {
  final SupabaseClient _client;
  MemorizationRemoteDataSourceImpl(this._client);

  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  @override
  Future<List<SurahModel>> fetchSurahs() async {
    final rows = await _client.from('surahs').select().order('id');
    return rows.map(SurahModel.fromJson).toList();
  }

  @override
  Future<List<AssignmentModel>> fetchPending(String studentId) async {
    final rows = await _client
        .from('memorization_assignments')
        .select('*, surahs(name_ar)')
        .eq('student_id', studentId)
        .eq('status', 'pending')
        .order('type');
    return rows.map(AssignmentModel.fromJson).toList();
  }

  @override
  Future<List<SessionModel>> fetchSessions(String studentId) async {
    final rows = await _client
        .from('memorization_sessions')
        .select('*, surahs(name_ar), evaluations(*)')
        .eq('student_id', studentId)
        .order('session_date', ascending: false)
        .order('created_at', ascending: false)
        .limit(100);
    return rows.map(SessionModel.fromJson).toList();
  }

  @override
  Future<void> save(SaveRecitationParams p) async {
    await _client.rpc('save_recitation', params: {
      'p_student_id': p.studentId,
      'p_session_type': p.type.db,
      'p_surah_id': p.surahId,
      'p_from_ayah': p.fromAyah,
      'p_to_ayah': p.toAyah,
      'p_status': p.status.db,
      'p_session_date': _date(p.sessionDate),
      'p_errors_count': p.errorsCount,
      'p_notes': p.notes,
      'p_assignment_id': p.assignmentId,
      'p_overall_rating': p.rating?.db,
      'p_quality_score': p.quality,
      'p_tajweed_score': p.tajweed,
      'p_pronunciation_score': p.pronunciation,
      'p_fluency_score': p.fluency,
      'p_revision_score': p.revision,
      'p_eval_notes': p.evalNotes,
      'p_next': [
        for (final n in p.next)
          {
            'type': n.type.db,
            'surah_id': n.surahId,
            'from_ayah': n.fromAyah,
            'to_ayah': n.toAyah,
            'due_date': n.dueDate == null ? null : _date(n.dueDate!),
            'notes': n.notes,
          },
      ],
    });
  }
}