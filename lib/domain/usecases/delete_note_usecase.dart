// lib/domain/usecases/delete_note_usecase.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../repositories/note_repository.dart';

class DeleteNoteUseCase {
  final NoteRepository _repository;
  DeleteNoteUseCase(this._repository);

  Future<Either<Failure, Unit>> call(String id) => _repository.deleteNote(id);
}
