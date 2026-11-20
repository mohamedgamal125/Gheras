import 'package:equatable/equatable.dart';

class Student extends Equatable {
  final String id;
  final String fullName;
  final String? username;
  final String? phone;
  final DateTime? birthDate;
  final DateTime joinedAt;
  final double monthlyFee;
  final bool isActive;
  final String? guardianName;
  final String? guardianPhone;
  final String? notes;
  final String? groupId;
  final String? groupName;

  const Student({
    required this.id,
    required this.fullName,
    this.username,
    this.phone,
    this.birthDate,
    required this.joinedAt,
    required this.monthlyFee,
    required this.isActive,
    this.guardianName,
    this.guardianPhone,
    this.notes,
    this.groupId,
    this.groupName,
  });

  @override
  List<Object?> get props => [
    id, fullName, username, phone, birthDate, joinedAt, monthlyFee,
    isActive, guardianName, guardianPhone, notes, groupId, groupName,
  ];
}