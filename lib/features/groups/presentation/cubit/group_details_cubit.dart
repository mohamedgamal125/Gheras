import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide Group;

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/students_usecases.dart';
import '../../domain/entities/group.dart';
import '../../domain/usecases/groups_usecases.dart';

sealed class GroupDetailsState extends Equatable {
  const GroupDetailsState();

  @override
  List<Object?> get props => [];
}

class GroupDetailsLoading extends GroupDetailsState {
  const GroupDetailsLoading();
}

class GroupDetailsError extends GroupDetailsState {
  final String message;
  const GroupDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

class GroupDetailsLoaded extends GroupDetailsState {
  final Group group;
  final List<GroupMember> members;
  final bool busy;

  const GroupDetailsLoaded({
    required this.group,
    required this.members,
    this.busy = false,
  });

  GroupDetailsLoaded copyWith({bool? busy}) => GroupDetailsLoaded(
    group: group,
    members: members,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [group, members, busy];
}

class GroupDetailsCubit extends Cubit<GroupDetailsState> {
  final GetGroup _getGroup;
  final GetGroupMembers _getMembers;
  final AssignStudentToGroup _assign;
  final GetStudents _getStudents;

  GroupDetailsCubit({
    required GetGroup getGroup,
    required GetGroupMembers getMembers,
    required AssignStudentToGroup assignStudent,
    required GetStudents getStudents,
  })  : _getGroup = getGroup,
        _getMembers = getMembers,
        _assign = assignStudent,
        _getStudents = getStudents,
        super(const GroupDetailsLoading());

  Future<void> load(String id, {bool silent = false}) async {
    final previous = state;
    if (!silent || previous is! GroupDetailsLoaded) {
      emit(const GroupDetailsLoading());
    }

    final groupResult = await _getGroup(id);
    await groupResult.match(
          (f) async => _fail(f.message, previous, silent),
          (group) async {
        final membersResult = await _getMembers(id);
        membersResult.match(
              (f) => _fail(f.message, previous, silent),
              (members) => emit(GroupDetailsLoaded(group: group, members: members)),
        );
      },
    );
  }

  void _fail(String message, GroupDetailsState previous, bool silent) {
    emit(
      silent && previous is GroupDetailsLoaded
          ? previous.copyWith(busy: false)
          : GroupDetailsError(message),
    );
  }

  /// Active students who are not already in this group.
  /// Students with no group come first.
  Future<Either<Failure, List<Student>>> candidates() async {
    final s = state;
    if (s is! GroupDetailsLoaded) return const Right([]);
    final r = await _getStudents(const NoParams());
    return r.map((all) {
      final list = all
          .where((st) => st.isActive && st.groupId != s.group.id)
          .toList()
        ..sort((a, b) {
          final byGroup = (a.groupName == null ? 0 : 1)
              .compareTo(b.groupName == null ? 0 : 1);
          return byGroup != 0 ? byGroup : a.fullName.compareTo(b.fullName);
        });
      return list;
    });
  }

  /// Returns an error message, or null on success.
  Future<String?> addStudents(List<String> studentIds) async {
    final s = state;
    if (s is! GroupDetailsLoaded || s.busy) return null;
    emit(s.copyWith(busy: true));

    String? error;
    for (final id in studentIds) {
      final r = await _assign(
        AssignStudentParams(studentId: id, groupId: s.group.id),
      );
      error = r.match((f) => f.message, (_) => null);
      if (error != null) break;
    }
    await load(s.group.id, silent: true);
    return error;
  }

  /// Returns an error message, or null on success.
  Future<String?> removeStudent(String studentId) async {
    final s = state;
    if (s is! GroupDetailsLoaded || s.busy) return null;
    emit(s.copyWith(busy: true));

    final r = await _assign(AssignStudentParams(studentId: studentId));
    final error = r.match((f) => f.message, (_) => null);
    await load(s.group.id, silent: true);
    return error;
  }
}