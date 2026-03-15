// lib/domain/repositories/ai_repository.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';

abstract class AiRepository {
  Future<Either<Failure, String>> summarizeText(String text);
}
