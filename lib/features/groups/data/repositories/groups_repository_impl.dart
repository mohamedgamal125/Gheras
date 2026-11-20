import 'package:fpdart/fpdart.dart' hide Group;

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/group.dart';
import '../../domain/repositories/groups_repository.dart';
import '../datasources/groups_remote_datasource.dart';

class GroupsRepositoryImpl implements GroupsRepository {
  final GroupsRemoteDataSource _ds;
  GroupsRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, List<Group>>> getGroups() =>
      guardCall<List<Group>>(() => _ds.fetchAll());

  @override
  Future<Either<Failure, Group>> getGroup(String id) =>
      guardCall<Group>(() => _ds.fetchOne(id));

  @override
  Future<Either<Failure, List<GroupMember>>> getMembers(String groupId) =>
      guardCall(() => _ds.fetchMembers(groupId));

  @override
  Future<Either<Failure, Unit>> saveGroup(SaveGroupParams params) =>
      guardCall(() async {
        await _ds.save(params);
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> assignStudent(AssignStudentParams params) =>
      guardCall(() async {
        await _ds.assign(params);
        return unit;
      });
}