import '../../domain/entities/student_overview.dart';

class MyStudentModel extends MyStudent {
  const MyStudentModel({
    required super.id,
    required super.fullName,
    super.username,
    super.groupName,
    super.groupDays,
    super.groupStartMinutes,
  });

  factory MyStudentModel.fromJson(Map<String, dynamic> j) {
    final memberships = (j['group_students'] as List?) ?? const [];
    Map<String, dynamic>? group;
    for (final m in memberships) {
      final row = m as Map<String, dynamic>;
      if (row['left_at'] == null) {
        group = row['groups'] as Map<String, dynamic>?;
        break;
      }
    }

    int? minutes;
    final t = group?['start_time'] as String?;
    if (t != null) {
      final p = t.split(':');
      minutes = int.parse(p[0]) * 60 + int.parse(p[1]);
    }

    return MyStudentModel(
      id: j['id'] as String,
      fullName: j['full_name'] as String,
      username: j['username'] as String?,
      groupName: group?['name'] as String?,
      groupDays: ((group?['days'] as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
      groupStartMinutes: minutes,
    );
  }
}

class StudentProgressModel extends StudentProgress {
  const StudentProgressModel({
    required super.sessionsCount,
    required super.ayahsMemorized,
    super.avgRatingPoints,
  });

  factory StudentProgressModel.fromJson(Map<String, dynamic> j) =>
      StudentProgressModel(
        sessionsCount: (j['sessions_count'] as num?)?.toInt() ?? 0,
        ayahsMemorized: (j['ayahs_memorized'] as num?)?.toInt() ?? 0,
        avgRatingPoints: (j['avg_rating_points'] as num?)?.toDouble(),
      );
}