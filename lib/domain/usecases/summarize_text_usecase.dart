// lib/domain/usecases/summarize_text_usecase.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/ai_repository.dart';

class SummarizeTextUseCase {
  final AiRepository _repository;
  SummarizeTextUseCase(this._repository);

  Future<Either<Failure, String>> call(String text) =>
      _repository.summarizeText(text);
}
