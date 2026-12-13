import '../../domain/entities/memorization_entities.dart';
import '../../domain/entities/memorization_enums.dart';

DateTime? _optDate(dynamic v) => v == null ? null : DateTime.parse(v as String);

class SurahModel extends Surah {
  const SurahModel({
    required super.id,
    required super.nameAr,
    required super.ayahCount,
  });

  factory SurahModel.fromJson(Map<String, dynamic> j) => SurahModel(
    id: (j['id'] as num).toInt(),
    nameAr: j['name_ar'] as String,
    ayahCount: (j['ayah_count'] as num).toInt(),
  );
}

class AssignmentModel extends Assignment {
  const AssignmentModel({
    required super.id,
    required super.studentId,
    required super.type,
    required super.surahId,
    required super.surahName,
    required super.fromAyah,
    required super.toAyah,
    super.dueDate,
    super.notes,
  });

  factory AssignmentModel.fromJson(Map<String, dynamic> j) {
    final surah = j['surahs'] as Map<String, dynamic>?;
    return AssignmentModel(
      id: j['id'] as String,
      studentId: j['student_id'] as String,
      type: SessionType.fromDb(j['type'] as String),
      surahId: (j['surah_id'] as num).toInt(),
      surahName: (surah?['name_ar'] as String?) ?? '',
      fromAyah: (j['from_ayah'] as num).toInt(),
      toAyah: (j['to_ayah'] as num).toInt(),
      dueDate: _optDate(j['due_date']),
      notes: j['notes'] as String?,
    );
  }
}

class SessionModel extends RecitationSession {
  const SessionModel({
    required super.id,
    required super.studentId,
    required super.date,
    required super.type,
    required super.surahId,
    required super.surahName,
    required super.fromAyah,
    required super.toAyah,
    required super.status,
    required super.errorsCount,
    super.notes,
    super.evaluation,
  });

  factory SessionModel.fromJson(Map<String, dynamic> j) {
    final surah = j['surahs'] as Map<String, dynamic>?;

    // One-to-one embeds arrive as a map; tolerate a list as well.
    dynamic ev = j['evaluations'];
    if (ev is List) ev = ev.isEmpty ? null : ev.first;
    final evMap = ev is Map<String, dynamic> ? ev : null;

    int? score(String key) => (evMap?[key] as num?)?.toInt();

    return SessionModel(
      id: j['id'] as String,
      studentId: j['student_id'] as String,
      date: DateTime.parse(j['session_date'] as String),
      type: SessionType.fromDb(j['session_type'] as String),
      surahId: (j['surah_id'] as num).toInt(),
      surahName: (surah?['name_ar'] as String?) ?? '',
      fromAyah: (j['from_ayah'] as num).toInt(),
      toAyah: (j['to_ayah'] as num).toInt(),
      status: SessionStatus.fromDb(j['status'] as String),
      errorsCount: (j['errors_count'] as num).toInt(),
      notes: j['notes'] as String?,
      evaluation: evMap == null
          ? null
          : SessionEvaluation(
        overallRating:
        OverallRating.fromDb(evMap['overall_rating'] as String),
        quality: score('quality_score'),
        tajweed: score('tajweed_score'),
        pronunciation: score('pronunciation_score'),
        fluency: score('fluency_score'),
        revision: score('revision_score'),
        notes: evMap['notes'] as String?,
      ),
    );
  }
}