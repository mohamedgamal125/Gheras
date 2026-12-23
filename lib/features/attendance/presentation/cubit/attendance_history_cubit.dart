import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/attendance_entities.dart';
import '../../domain/entities/attendance_params.dart';
import '../../domain/usecases/attendance_usecases.dart';

sealed class AttendanceHistoryState extends Equatable {
  final DateTime month;
  const AttendanceHistoryState(this.month);

  @override
  List<Object?> get props => [month];
}

class AttendanceHistoryLoading extends AttendanceHistoryState {
  const AttendanceHistoryLoading(super.month);
}

class AttendanceHistoryError extends AttendanceHistoryState {
  final String message;
  const AttendanceHistoryError(super.month, this.message);

  @override
  List<Object?> get props => [month, message];
}

class AttendanceHistoryLoaded extends AttendanceHistoryState {
  final MonthAttendance data;
  const AttendanceHistoryLoaded(super.month, this.data);

  @override
  List<Object?> get props => [month, data];
}

class AttendanceHistoryCubit extends Cubit<AttendanceHistoryState> {
  final GetStudentMonthAttendance _get;
  String? _studentId;

  AttendanceHistoryCubit(this._get)
      : super(AttendanceHistoryLoading(_monthOf(DateTime.now())));

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  bool get canGoNext => state.month.isBefore(_monthOf(DateTime.now()));

  Future<void> load(String studentId, {DateTime? month}) async {
    _studentId = studentId;
    final m = month ?? state.month;
    emit(AttendanceHistoryLoading(m));

    final r = await _get(StudentMonthParams(studentId: studentId, month: m));
    // The user moved to another month while this was loading: drop it.
    if (isClosed || state.month != m) return;

    r.match(
          (f) => emit(AttendanceHistoryError(m, f.message)),
          (data) => emit(AttendanceHistoryLoaded(m, data)),
    );
  }

  Future<void> reload() async {
    final id = _studentId;
    if (id != null) await load(id);
  }

  void previousMonth() => _shift(-1);

  void nextMonth() {
    if (canGoNext) _shift(1);
  }

  void _shift(int delta) {
    final id = _studentId;
    if (id == null) return;
    load(id, month: DateTime(state.month.year, state.month.month + delta));
  }
}