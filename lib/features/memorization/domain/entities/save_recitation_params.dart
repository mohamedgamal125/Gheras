import 'memorization_enums.dart';

class NextAssignmentInput {
  final SessionType type;
  final int surahId;
  final int fromAyah;
  final int toAyah;
  final DateTime? dueDate;
  final String? notes;

  const NextAssignmentInput({
    required this.type,
    required this.surahId,
    required this.fromAyah,
    required this.toAyah,
    this.dueDate,
    this.notes,
  });
}

class SaveRecitationParams {
  final String studentId;
  final DateTime sessionDate;
  final SessionType type;
  final int surahId;
  final int fromAyah;
  final int toAyah;
  final SessionStatus status;
  final int errorsCount;
  final String? notes;
  final String? assignmentId;
  final OverallRating? rating;
  final int? quality;
  final int? tajweed;
  final int? pronunciation;
  final int? fluency;
  final int? revision;
  final String? evalNotes;
  final List<NextAssignmentInput> next;

  const SaveRecitationParams({
    required this.studentId,
    required this.sessionDate,
    required this.type,
    required this.surahId,
    required this.fromAyah,
    required this.toAyah,
    required this.status,
    this.errorsCount = 0,
    this.notes,
    this.assignmentId,
    this.rating,
    this.quality,
    this.tajweed,
    this.pronunciation,
    this.fluency,
    this.revision,
    this.evalNotes,
    this.next = const [],
  });
}