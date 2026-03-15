// lib/domain/repositories/note_repository.dart
import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/note.dart';

abstract class NoteRepository {
  Future<Either<Failure, List<Note>>> getAllNotes();
  Future<Either<Failure, Note>> getNoteById(String id);
  Future<Either<Failure, Unit>> saveNote(Note note);
  Future<Either<Failure, Unit>> deleteNote(String id);
}
