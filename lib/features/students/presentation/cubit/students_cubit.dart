import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/students_usecases.dart';
import 'students_state.dart';

class StudentsCubit extends Cubit<StudentsState> {
  final GetStudents _getStudents;

  StudentsCubit({required GetStudents getStudents})
      : _getStudents = getStudents,
        super(const StudentsLoading());

  /// silent = keep the current list on screen while refreshing.
  Future<void> load({bool silent = false}) async {
    final previous = state;
    if (!silent || previous is! StudentsLoaded) emit(const StudentsLoading());

    final result = await _getStudents(const NoParams());
    result.match(
          (failure) {
        if (!(silent && previous is StudentsLoaded)) {
          emit(StudentsError(failure.message));
        }
      },
          (list) => emit(
        StudentsLoaded(
          students: list,
          query: previous is StudentsLoaded ? previous.query : '',
          filter: previous is StudentsLoaded
              ? previous.filter
              : StudentFilter.active,
        ),
      ),
    );
  }

  void search(String query) {
    final s = state;
    if (s is StudentsLoaded) emit(s.copyWith(query: query));
  }

  void setFilter(StudentFilter filter) {
    final s = state;
    if (s is StudentsLoaded) emit(s.copyWith(filter: filter));
  }
}