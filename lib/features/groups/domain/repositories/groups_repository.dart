import 'package:fpdart/fpdart.dart' hide Group;

import '../../../../core/error/failures.dart';
import '../entities/group.dart';

abstract class GroupsRepository {
  Future<Either<Failure, List<Group>>> getGroups();
  Future<Either<Failure, Group>> getGroup(String id);
  Future<Either<Failure, List<GroupMember>>> getMembers(String groupId);
  Future<Either<Failure, Unit>> saveGroup(SaveGroupParams params);
  Future<Either<Failure, Unit>> assignStudent(AssignStudentParams params);
}