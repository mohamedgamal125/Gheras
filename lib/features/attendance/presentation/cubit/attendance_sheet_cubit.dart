import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/attendance_entities.dart';
import '../../domain/entities/attendance_params.dart';
import '../../domain/usecases/attendance_usecases.dart';

sealed class AttendanceSheetState extends Equatable {
  const AttendanceSheetState();

  @override
  List<Object?> get props => [];
}

class AttendanceSheetLoading extends AttendanceSheetState {
  const AttendanceSheetLoading();
}

class AttendanceSheetError extends AttendanceSheetState {
  final String message;
  const AttendanceSheetError(this.message);

  @override
  List<Object?> get props => [message];
}

class AttendanceSheetLoaded extends AttendanceSheetState {
  final String groupId;
  final DateTime date;
  final List<SheetEntry> entries;

  /// What is stored in the database.
  final Map<String, AttendanceStatus> saved;

  /// What is on screen right now.
  final Map<String, AttendanceStatus> marks;
  final bool busy;

  const AttendanceSheetLoaded({
    required this.groupId,
    required this.date,
    required this.entries,
    required this.saved,
    required this.marks,
    this.busy = false,
  });

  bool get dirty => !mapEquals(saved, marks);

  int get changesCount =>
      marks.entries.where((e) => saved[e.key] != e.value).length;

  int get unmarkedCount => entries.length - marks.length;

  int countOf(AttendanceStatus s) => marks.values.where((v) => v == s).length;

  AttendanceSheetLoaded copyWith({
    Map<String, AttendanceStatus>? saved,
    Map<String, AttendanceStatus>? marks,
    bool? busy,
  }) =>
      AttendanceSheetLoaded(
        groupId: groupId,
        date: date,
        entries: entries,
        saved: saved ?? this.saved,
        marks: marks ?? this.marks,
        busy: busy ?? this.busy,
      );

  @override
  List<Object?> get props => [groupId, date, entries, saved, marks, busy];
}

class AttendanceSheetCubit extends Cubit<AttendanceSheetState> {
  final GetAttendanceSheet _getSheet;
  final SaveAttendance _save;
  int _request = 0;

  AttendanceSheetCubit({
    required GetAttendanceSheet getSheet,
    required SaveAttendance saveAttendance,
  })  : _getSheet = getSheet,
        _save = saveAttendance,
        super(const AttendanceSheetLoading());

  Future<void> load(String groupId, DateTime date) async {
    final request = ++_request;
    emit(const AttendanceSheetLoading());

    final r = await _getSheet(SheetParams(groupId: groupId, date: date));
    // A newer load started meanwhile (fast date changes): drop this result.
    if (request != _request || isClosed) return;

    r.match(
          (f) => emit(AttendanceSheetError(f.message)),
          (entries) {
        final saved = <String, AttendanceStatus>{
          for (final e in entries)
            if (e.status != null) e.studentId: e.status!,
        };
        emit(AttendanceSheetLoaded(
          groupId: groupId,
          date: date,
          entries: entries,
          saved: saved,
          marks: Map.of(saved),
        ));
      },
    );
  }

  void mark(String studentId, AttendanceStatus status) {
    final s = state;
    if (s is! AttendanceSheetLoaded || s.busy) return;
    emit(s.copyWith(marks: {...s.marks, studentId: status}));
  }

  /// Marks only the students who have no status yet.
  void markUnmarkedPresent() {
    final s = state;
    if (s is! AttendanceSheetLoaded || s.busy) return;
    final marks = Map.of(s.marks);
    for (final e in s.entries) {
      marks.putIfAbsent(e.studentId, () => AttendanceStatus.present);
    }
    emit(s.copyWith(marks: marks));
  }

  /// Returns an error message, or null on success.
  Future<String?> save() async {
    final s = state;
    if (s is! AttendanceSheetLoaded || s.busy || !s.dirty) return null;

    emit(s.copyWith(busy: true));

    final changes = <String, AttendanceStatus>{
      for (final e in s.marks.entries)
        if (s.saved[e.key] != e.value) e.key: e.value,
    };
    final r = await _save(SaveAttendanceParams(
      groupId: s.groupId,
      date: s.date,
      marks: changes,
    ));

    if (isClosed) return null;
    final error = r.match<String?>((f) => f.message, (_) => null);
    if (error != null) {
      emit(s.copyWith(busy: false));
      return error;
    }
    emit(s.copyWith(saved: Map.of(s.marks), busy: false));
    return null;
  }
}