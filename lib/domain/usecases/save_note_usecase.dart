// lib/domain/usecases/save_note_usecase.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class SaveNoteUseCase {
  final NoteRepository _repository;
  SaveNoteUseCase(this._repository);

  Future<Either<Failure, Unit>> call(Note note) => _repository.saveNote(note);
}
