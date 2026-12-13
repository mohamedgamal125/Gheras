import '../../domain/entities/student.dart';

class StudentModel extends Student {
  const StudentModel({
    required super.id,
    required super.fullName,
    super.username,
    super.phone,
    super.birthDate,
    required super.joinedAt,
    required super.monthlyFee,
    required super.isActive,
    super.guardianName,
    super.guardianPhone,
    super.notes,
    super.groupId,
    super.groupName,
  });

  factory StudentModel.fromJson(Map<String, dynamic> j) {
    final memberships = (j['group_students'] as List?) ?? const [];
    Map<String, dynamic>? active;
    for (final m in memberships) {
      final row = m as Map<String, dynamic>;
      if (row['left_at'] == null) {
        active = row;
        break;
      }
    }
    final group = active?['groups'] as Map<String, dynamic>?;

    return StudentModel(
      id: j['id'] as String,
      fullName: j['full_name'] as String,
      username: j['username'] as String?,
      phone: j['phone'] as String?,
      birthDate: j['birth_date'] == null
          ? null
          : DateTime.parse(j['birth_date'] as String),
      joinedAt: DateTime.parse(j['joined_at'] as String),
      monthlyFee: (j['monthly_fee'] as num).toDouble(),
      isActive: j['is_active'] as bool,
      guardianName: j['guardian_name'] as String?,
      guardianPhone: j['guardian_phone'] as String?,
      notes: j['notes'] as String?,
      groupId: active?['group_id'] as String?,
      groupName: group?['name'] as String?,
    );
  }
}