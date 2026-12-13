import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/memorization_entities.dart';
import '../entities/save_recitation_params.dart';
import '../repositories/memorization_repository.dart';

class GetSurahs implements UseCase<List<Surah>, NoParams> {
  final MemorizationRepository _repo;
  const GetSurahs(this._repo);

  @override
  Future<Either<Failure, List<Surah>>> call(NoParams params) =>
      _repo.getSurahs();
}

class GetPendingAssignments implements UseCase<List<Assignment>, String> {
  final MemorizationRepository _repo;
  const GetPendingAssignments(this._repo);

  @override
  Future<Either<Failure, List<Assignment>>> call(String studentId) =>
      _repo.getPendingAssignments(studentId);
}

class GetStudentSessions implements UseCase<List<RecitationSession>, String> {
  final MemorizationRepository _repo;
  const GetStudentSessions(this._repo);

  @override
  Future<Either<Failure, List<RecitationSession>>> call(String studentId) =>
      _repo.getSessions(studentId);
}

class SaveRecitation implements UseCase<Unit, SaveRecitationParams> {
  final MemorizationRepository _repo;
  const SaveRecitation(this._repo);

  @override
  Future<Either<Failure, Unit>> call(SaveRecitationParams params) =>
      _repo.saveRecitation(params);
}