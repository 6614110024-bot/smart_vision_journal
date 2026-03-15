// lib/domain/usecases/get_all_notes_usecase.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/note.dart';
import '../repositories/note_repository.dart';

class GetAllNotesUseCase {
  final NoteRepository _repository;
  GetAllNotesUseCase(this._repository);

  Future<Either<Failure, List<Note>>> call() => _repository.getAllNotes();
}
