import 'package:fpdart/fpdart.dart' hide Group;

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/group.dart';
import '../repositories/groups_repository.dart';

class GetGroups implements UseCase<List<Group>, NoParams> {
  final GroupsRepository _repo;
  const GetGroups(this._repo);

  @override
  Future<Either<Failure, List<Group>>> call(NoParams params) =>
      _repo.getGroups();
}

class GetGroup implements UseCase<Group, String> {
  final GroupsRepository _repo;
  const GetGroup(this._repo);

  @override
  Future<Either<Failure, Group>> call(String id) => _repo.getGroup(id);
}

class GetGroupMembers implements UseCase<List<GroupMember>, String> {
  final GroupsRepository _repo;
  const GetGroupMembers(this._repo);

  @override
  Future<Either<Failure, List<GroupMember>>> call(String groupId) =>
      _repo.getMembers(groupId);
}

class SaveGroup implements UseCase<Unit, SaveGroupParams> {
  final GroupsRepository _repo;
  const SaveGroup(this._repo);

  @override
  Future<Either<Failure, Unit>> call(SaveGroupParams params) =>
      _repo.saveGroup(params);
}

class AssignStudentToGroup implements UseCase<Unit, AssignStudentParams> {
  final GroupsRepository _repo;
  const AssignStudentToGroup(this._repo);

  @override
  Future<Either<Failure, Unit>> call(AssignStudentParams params) =>
      _repo.assignStudent(params);
}