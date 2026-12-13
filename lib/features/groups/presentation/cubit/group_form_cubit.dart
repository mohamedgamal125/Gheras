import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/group.dart';
import '../../domain/usecases/groups_usecases.dart';

sealed class GroupFormState extends Equatable {
  const GroupFormState();

  @override
  List<Object?> get props => [];
}

class GroupFormIdle extends GroupFormState {
  const GroupFormIdle();
}

class GroupFormSubmitting extends GroupFormState {
  const GroupFormSubmitting();
}

class GroupFormSuccess extends GroupFormState {
  const GroupFormSuccess();
}

class GroupFormFailure extends GroupFormState {
  final String message;
  const GroupFormFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class GroupFormCubit extends Cubit<GroupFormState> {
  final SaveGroup _save;

  GroupFormCubit({required SaveGroup saveGroup})
      : _save = saveGroup,
        super(const GroupFormIdle());

  Future<void> save(SaveGroupParams params) async {
    emit(const GroupFormSubmitting());
    final r = await _save(params);
    r.match(
          (f) => emit(GroupFormFailure(f.message)),
          (_) => emit(const GroupFormSuccess()),
    );
  }
}
