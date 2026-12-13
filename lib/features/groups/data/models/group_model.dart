import '../../domain/entities/group.dart';

class GroupModel extends Group {
  const GroupModel({
    required super.id,
    required super.name,
    required super.days,
    required super.startMinutes,
    super.defaultFee,
    required super.isActive,
    super.activeCount,
  });

  factory GroupModel.fromJson(Map<String, dynamic> j) {
    final memberships = (j['group_students'] as List?) ?? const [];
    final active = memberships
        .where((m) => (m as Map<String, dynamic>)['left_at'] == null)
        .length;

    return GroupModel(
      id: j['id'] as String,
      name: j['name'] as String,
      days: (j['days'] as List).map((e) => (e as num).toInt()).toList(),
      startMinutes: _parseTime(j['start_time'] as String),
      defaultFee: (j['default_fee'] as num?)?.toDouble(),
      isActive: j['is_active'] as bool,
      activeCount: active,
    );
  }

  static int _parseTime(String t) {
    final p = t.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }
}