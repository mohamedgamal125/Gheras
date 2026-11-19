import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.id,
    required super.fullName,
    required super.role,
    required super.isActive,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) => AppUserModel(
    id: json['id'] as String,
    fullName: (json['full_name'] as String?) ?? '',
    role: json['role'] == 'sheikh' ? UserRole.sheikh : UserRole.student,
    isActive: (json['is_active'] as bool?) ?? true,
  );
}