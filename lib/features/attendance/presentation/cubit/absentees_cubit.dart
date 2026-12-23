import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/attendance_entities.dart';
import '../../domain/entities/attendance_params.dart';
import '../../domain/usecases/attendance_usecases.dart';

sealed class AbsenteesState extends Equatable {
  final DateTime month;
  final int minAbsences;
  const AbsenteesState(this.month, this.minAbsences);

  @override
  List<Object?> get props => [month, minAbsences];
}

class AbsenteesLoading extends AbsenteesState {
  const AbsenteesLoading(super.month, super.minAbsences);
}

class AbsenteesError extends AbsenteesState {
  final String message;
  const AbsenteesError(super.month, super.minAbsences, this.message);

  @override
  List<Object?> get props => [month, minAbsences, message];
}

class AbsenteesLoaded extends AbsenteesState {
  final List<AbsenteeRow> rows;
  const AbsenteesLoaded(super.month, super.minAbsences, this.rows);

  @override
  List<Object?> get props => [month, minAbsences, rows];
}

class AbsenteesCubit extends Cubit<AbsenteesState> {
  final GetAbsentees _get;
  int _request = 0;

  AbsenteesCubit(this._get)
      : super(AbsenteesLoading(_monthOf(DateTime.now()), 3));

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  bool get canGoNext => state.month.isBefore(_monthOf(DateTime.now()));

  Future<void> load({DateTime? month, int? minAbsences}) async {
    final m = month ?? state.month;
    final min = minAbsences ?? state.minAbsences;
    final request = ++_request;
    emit(AbsenteesLoading(m, min));

    final r = await _get(AbsenteesParams(
      from: DateTime(m.year, m.month, 1),
      to: DateTime(m.year, m.month + 1, 0),
      minAbsences: min,
    ));
    if (request != _request || isClosed) return;

    r.match(
          (f) => emit(AbsenteesError(m, min, f.message)),
          (rows) => emit(AbsenteesLoaded(m, min, rows)),
    );
  }

  void previousMonth() => load(
    month: DateTime(state.month.year, state.month.month - 1),
  );

  void nextMonth() {
    if (canGoNext) {
      load(month: DateTime(state.month.year, state.month.month + 1));
    }
  }

  void setMin(int value) => load(minAbsences: value);
}