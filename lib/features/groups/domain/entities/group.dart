import 'package:equatable/equatable.dart';

class Group extends Equatable {
  final String id;
  final String name;
  final List<int> days; // 0 = Sunday ... 6 = Saturday
  final int startMinutes; // minutes since midnight
  final double? defaultFee;
  final bool isActive;
  final int activeCount;

  const Group({
    required this.id,
    required this.name,
    required this.days,
    required this.startMinutes,
    this.defaultFee,
    required this.isActive,
    this.activeCount = 0,
  });

  @override
  List<Object?> get props =>
      [id, name, days, startMinutes, defaultFee, isActive, activeCount];
}

class GroupMember extends Equatable {
  final String studentId;
  final String fullName;
  final String? phone;

  const GroupMember({
    required this.studentId,
    required this.fullName,
    this.phone,
  });

  @override
  List<Object?> get props => [studentId, fullName, phone];
}

class SaveGroupParams extends Equatable {
  final String? id; // null = create
  final String name;
  final List<int> days;
  final int startMinutes;
  final double? defaultFee;
  final bool isActive;

  const SaveGroupParams({
    this.id,
    required this.name,
    required this.days,
    required this.startMinutes,
    this.defaultFee,
    this.isActive = true,
  });

  @override
  List<Object?> get props =>
      [id, name, days, startMinutes, defaultFee, isActive];
}

class AssignStudentParams extends Equatable {
  final String studentId;
  final String? groupId; // null = remove from his current group
  const AssignStudentParams({required this.studentId, this.groupId});

  @override
  List<Object?> get props => [studentId, groupId];
}