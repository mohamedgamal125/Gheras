import 'package:equatable/equatable.dart';

enum UserRole { sheikh, student }

class AppUser extends Equatable {
  final String id;
  final String fullName;
  final UserRole role;
  final bool isActive;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.role,
    required this.isActive,
  });

  @override
  List<Object?> get props => [id, fullName, role, isActive];
}