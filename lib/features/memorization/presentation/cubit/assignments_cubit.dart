import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/memorization_entities.dart';
import '../../domain/usecases/memorization_usecases.dart';

sealed class AssignmentsState extends Equatable {
  const AssignmentsState();

  @override
  List<Object?> get props => [];
}

class AssignmentsLoading extends AssignmentsState {
  const AssignmentsLoading();
}

class AssignmentsError extends AssignmentsState {
  final String message;
  const AssignmentsError(this.message);

  @override
  List<Object?> get props => [message];
}

class AssignmentsLoaded extends AssignmentsState {
  final List<Assignment> items;
  const AssignmentsLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class AssignmentsCubit extends Cubit<AssignmentsState> {
  final GetPendingAssignments _get;

  AssignmentsCubit(this._get) : super(const AssignmentsLoading());

  Future<void> load(String studentId, {bool silent = false}) async {
    final previous = state;
    if (!silent || previous is! AssignmentsLoaded) {
      emit(const AssignmentsLoading());
    }
    final r = await _get(studentId);
    r.match(
          (f) {
        if (!(silent && previous is AssignmentsLoaded)) {
          emit(AssignmentsError(f.message));
        }
      },
          (items) => emit(AssignmentsLoaded(items)),
    );
  }
}