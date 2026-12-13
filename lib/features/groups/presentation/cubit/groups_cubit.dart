import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/group.dart';
import '../../domain/usecases/groups_usecases.dart';

sealed class GroupsState extends Equatable {
  const GroupsState();

  @override
  List<Object?> get props => [];
}

class GroupsLoading extends GroupsState {
  const GroupsLoading();
}

class GroupsError extends GroupsState {
  final String message;
  const GroupsError(this.message);

  @override
  List<Object?> get props => [message];
}

class GroupsLoaded extends GroupsState {
  final List<Group> groups;
  const GroupsLoaded(this.groups);

  @override
  List<Object?> get props => [groups];
}

class GroupsCubit extends Cubit<GroupsState> {
  final GetGroups _getGroups;

  GroupsCubit({required GetGroups getGroups})
      : _getGroups = getGroups,
        super(const GroupsLoading());

  Future<void> load({bool silent = false}) async {
    final previous = state;
    if (!silent || previous is! GroupsLoaded) emit(const GroupsLoading());
    final r = await _getGroups(const NoParams());
    r.match(
          (f) {
        if (!(silent && previous is GroupsLoaded)) emit(GroupsError(f.message));
      },
          (list) => emit(GroupsLoaded(list)),
    );
  }
}