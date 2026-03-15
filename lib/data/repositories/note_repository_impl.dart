// lib/data/repositories/note_repository_impl.dart
import 'package:dartz/dartz.dart';
import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/local/note_local_datasource.dart';
import '../models/note_model.dart';

class NoteRepositoryImpl implements NoteRepository {
  final NoteLocalDataSource localDataSource;

  NoteRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Note>>> getAllNotes() async {
    try {
      final models = await localDataSource.getAllNotes();
      return Right(models.map((m) => m.toEntity()).toList());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Note>> getNoteById(String id) async {
    try {
      final model = await localDataSource.getNoteById(id);
      if (model == null) return const Left(DatabaseFailure('Note not found'));
      return Right(model.toEntity());
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }

  @override
Future<Either<Failure, Unit>> saveNote(Note note) async {
  try {
    await localDataSource.saveNote(NoteModel.fromEntity(note));
    return const Right(unit);
  } on DatabaseException catch (e) {
    return Left(DatabaseFailure(e.message));
  } catch (e) {                              // ✅ เพิ่ม catch ทั่วไป
    return Left(DatabaseFailure(e.toString()));
  }
}

  @override
  Future<Either<Failure, Unit>> deleteNote(String id) async {
    try {
      await localDataSource.deleteNote(id);
      return const Right(unit);
    } on DatabaseException catch (e) {
      return Left(DatabaseFailure(e.message));
    }
  }
}
