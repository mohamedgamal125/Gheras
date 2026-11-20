import 'package:equatable/equatable.dart';

class CreateStudentParams extends Equatable {
  final String fullName;
  final String username;
  final String password;
  final String? phone;
  final DateTime? birthDate;
  final double monthlyFee;
  final String? guardianName;
  final String? guardianPhone;
  final String? notes;

  const CreateStudentParams({
    required this.fullName,
    required this.username,
    required this.password,
    this.phone,
    this.birthDate,
    required this.monthlyFee,
    this.guardianName,
    this.guardianPhone,
    this.notes,
  });

  @override
  List<Object?> get props => [
    fullName, username, password, phone, birthDate, monthlyFee,
    guardianName, guardianPhone, notes,
  ];
}

class UpdateStudentParams extends Equatable {
  final String id;
  final String fullName;
  final String? phone;
  final DateTime? birthDate;
  final double monthlyFee;
  final String? guardianName;
  final String? guardianPhone;
  final String? notes;

  const UpdateStudentParams({
    required this.id,
    required this.fullName,
    this.phone,
    this.birthDate,
    required this.monthlyFee,
    this.guardianName,
    this.guardianPhone,
    this.notes,
  });

  @override
  List<Object?> get props => [
    id, fullName, phone, birthDate, monthlyFee,
    guardianName, guardianPhone, notes,
  ];
}

class SetActiveParams extends Equatable {
  final String studentId;
  final bool active;
  const SetActiveParams(this.studentId, this.active);

  @override
  List<Object?> get props => [studentId, active];
}

class ResetPasswordParams extends Equatable {
  final String studentId;
  final String newPassword;
  const ResetPasswordParams(this.studentId, this.newPassword);

  @override
  List<Object?> get props => [studentId, newPassword];
}