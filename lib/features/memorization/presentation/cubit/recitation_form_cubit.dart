import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/memorization_entities.dart';
import '../../domain/entities/save_recitation_params.dart';
import '../../domain/usecases/memorization_usecases.dart';

sealed class RecitationFormState extends Equatable {
  const RecitationFormState();

  @override
  List<Object?> get props => [];
}

class RecitationFormLoading extends RecitationFormState {
  const RecitationFormLoading();
}

class RecitationFormError extends RecitationFormState {
  final String message;
  const RecitationFormError(this.message);

  @override
  List<Object?> get props => [message];
}

class RecitationFormReady extends RecitationFormState {
  final List<Surah> surahs;
  final List<Assignment> assignments;
  final bool busy;

  const RecitationFormReady({
    required this.surahs,
    required this.assignments,
    this.busy = false,
  });

  RecitationFormReady copyWith({bool? busy}) => RecitationFormReady(
    surahs: surahs,
    assignments: assignments,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [surahs, assignments, busy];
}

class RecitationFormCubit extends Cubit<RecitationFormState> {
  final GetSurahs _getSurahs;
  final GetPendingAssignments _getPending;
  final SaveRecitation _save;

  RecitationFormCubit({
    required GetSurahs getSurahs,
    required GetPendingAssignments getPending,
    required SaveRecitation saveRecitation,
  })  : _getSurahs = getSurahs,
        _getPending = getPending,
        _save = saveRecitation,
        super(const RecitationFormLoading());

  Future<void> load(String studentId) async {
    emit(const RecitationFormLoading());
    final s = await _getSurahs(const NoParams());
    final a = await _getPending(studentId);

    final error = s.match<String?>((f) => f.message, (_) => null) ??
        a.match<String?>((f) => f.message, (_) => null);
    if (error != null) {
      emit(RecitationFormError(error));
      return;
    }
    emit(RecitationFormReady(
      surahs: s.getOrElse((_) => const []),
      assignments: a.getOrElse((_) => const []),
    ));
  }

  /// Returns an error message, or null on success.
  Future<String?> save(SaveRecitationParams params) async {
    final s = state;
    if (s is! RecitationFormReady) return 'تعذر الحفظ';
    if (s.busy) return 'جاري الحفظ...';

    emit(s.copyWith(busy: true));
    final r = await _save(params);
    emit(s.copyWith(busy: false));
    return r.match<String?>((f) => f.message, (_) => null);
  }
}