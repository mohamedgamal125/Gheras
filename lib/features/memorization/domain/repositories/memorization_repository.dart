import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/memorization_entities.dart';
import '../entities/save_recitation_params.dart';

abstract class MemorizationRepository {
  Future<Either<Failure, List<Surah>>> getSurahs();
  Future<Either<Failure, List<Assignment>>> getPendingAssignments(String studentId);
  Future<Either<Failure, List<RecitationSession>>> getSessions(String studentId);
  Future<Either<Failure, Unit>> saveRecitation(SaveRecitationParams params);
}