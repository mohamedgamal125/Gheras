import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/memorization_entities.dart';
import '../../domain/usecases/memorization_usecases.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryError extends HistoryState {
  final String message;
  const HistoryError(this.message);

  @override
  List<Object?> get props => [message];
}

class HistoryLoaded extends HistoryState {
  final List<RecitationSession> sessions;
  const HistoryLoaded(this.sessions);

  @override
  List<Object?> get props => [sessions];
}

class HistoryCubit extends Cubit<HistoryState> {
  final GetStudentSessions _get;

  HistoryCubit(this._get) : super(const HistoryLoading());

  Future<void> load(String studentId) async {
    emit(const HistoryLoading());
    final r = await _get(studentId);
    r.match(
          (f) => emit(HistoryError(f.message)),
          (list) => emit(HistoryLoaded(list)),
    );
  }
}