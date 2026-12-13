import 'package:equatable/equatable.dart';

import '../../../memorization/domain/entities/memorization_enums.dart';

class MyStudent extends Equatable {
  final String id;
  final String fullName;
  final String? username;
  final String? groupName;
  final List<int> groupDays;
  final int? groupStartMinutes;

  const MyStudent({
    required this.id,
    required this.fullName,
    this.username,
    this.groupName,
    this.groupDays = const [],
    this.groupStartMinutes,
  });

  @override
  List<Object?> get props =>
      [id, fullName, username, groupName, groupDays, groupStartMinutes];
}

class StudentProgress extends Equatable {
  static const int totalAyahs = 6236;

  final int sessionsCount;
  final int ayahsMemorized;

  /// 4 = excellent ... 1 = needs improvement; null when no evaluations yet.
  final double? avgRatingPoints;

  const StudentProgress({
    required this.sessionsCount,
    required this.ayahsMemorized,
    this.avgRatingPoints,
  });

  double get fraction =>
      (ayahsMemorized / totalAyahs).clamp(0.0, 1.0).toDouble();

  OverallRating? get averageRating {
    final p = avgRatingPoints;
    if (p == null) return null;
    if (p >= 3.5) return OverallRating.excellent;
    if (p >= 2.5) return OverallRating.veryGood;
    if (p >= 1.5) return OverallRating.good;
    return OverallRating.needsImprovement;
  }

  @override
  List<Object?> get props => [sessionsCount, ayahsMemorized, avgRatingPoints];
}