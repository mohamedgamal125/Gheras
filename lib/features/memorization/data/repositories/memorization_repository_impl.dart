import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';
import '../../domain/entities/memorization_entities.dart';
import '../../domain/entities/save_recitation_params.dart';
import '../../domain/repositories/memorization_repository.dart';
import '../datasources/memorization_remote_datasource.dart';

class MemorizationRepositoryImpl implements MemorizationRepository {
  final MemorizationRemoteDataSource _ds;
  MemorizationRepositoryImpl(this._ds);

  List<Surah>? _surahsCache; // static reference data, fetched once

  @override
  Future<Either<Failure, List<Surah>>> getSurahs() => guardCall(() async {
    return _surahsCache ??= await _ds.fetchSurahs();
  });

  @override
  Future<Either<Failure, List<Assignment>>> getPendingAssignments(
      String studentId) =>
      guardCall<List<Assignment>>(() => _ds.fetchPending(studentId));

  @override
  Future<Either<Failure, List<RecitationSession>>> getSessions(
      String studentId) =>
      guardCall<List<RecitationSession>>(() => _ds.fetchSessions(studentId));

  @override
  Future<Either<Failure, Unit>> saveRecitation(SaveRecitationParams params) =>
      guardCall(() async {
        await _ds.save(params);
        return unit;
      });
}