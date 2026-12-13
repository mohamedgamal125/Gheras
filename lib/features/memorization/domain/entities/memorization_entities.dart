import 'package:equatable/equatable.dart';

import 'memorization_enums.dart';

String ayahRangeLabel(String surahName, int from, int to) =>
    from == to ? '$surahName: آية $from' : '$surahName: من آية $from إلى $to';

class Surah extends Equatable {
  final int id;
  final String nameAr;
  final int ayahCount;

  const Surah({required this.id, required this.nameAr, required this.ayahCount});

  @override
  List<Object?> get props => [id, nameAr, ayahCount];
}

class Assignment extends Equatable {
  final String id;
  final String studentId;
  final SessionType type;
  final int surahId;
  final String surahName;
  final int fromAyah;
  final int toAyah;
  final DateTime? dueDate;
  final String? notes;

  const Assignment({
    required this.id,
    required this.studentId,
    required this.type,
    required this.surahId,
    required this.surahName,
    required this.fromAyah,
    required this.toAyah,
    this.dueDate,
    this.notes,
  });

  String get rangeLabel => ayahRangeLabel(surahName, fromAyah, toAyah);

  @override
  List<Object?> get props =>
      [id, studentId, type, surahId, surahName, fromAyah, toAyah, dueDate, notes];
}

class SessionEvaluation extends Equatable {
  final OverallRating overallRating;
  final int? quality;
  final int? tajweed;
  final int? pronunciation;
  final int? fluency;
  final int? revision;
  final String? notes;

  const SessionEvaluation({
    required this.overallRating,
    this.quality,
    this.tajweed,
    this.pronunciation,
    this.fluency,
    this.revision,
    this.notes,
  });

  bool get hasScores =>
      quality != null ||
          tajweed != null ||
          pronunciation != null ||
          fluency != null ||
          revision != null;

  @override
  List<Object?> get props =>
      [overallRating, quality, tajweed, pronunciation, fluency, revision, notes];
}

class RecitationSession extends Equatable {
  final String id;
  final String studentId;
  final DateTime date;
  final SessionType type;
  final int surahId;
  final String surahName;
  final int fromAyah;
  final int toAyah;
  final SessionStatus status;
  final int errorsCount;
  final String? notes;
  final SessionEvaluation? evaluation;

  const RecitationSession({
    required this.id,
    required this.studentId,
    required this.date,
    required this.type,
    required this.surahId,
    required this.surahName,
    required this.fromAyah,
    required this.toAyah,
    required this.status,
    required this.errorsCount,
    this.notes,
    this.evaluation,
  });

  String get rangeLabel => ayahRangeLabel(surahName, fromAyah, toAyah);

  @override
  List<Object?> get props => [
    id, studentId, date, type, surahId, surahName, fromAyah, toAyah,
    status, errorsCount, notes, evaluation,
  ];
}