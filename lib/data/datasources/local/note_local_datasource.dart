// lib/data/datasources/local/note_local_datasource.dart
import 'package:sqflite/sqflite.dart';
import '../../../core/error/exceptions.dart' as core_exceptions;
import '../../models/note_model.dart';

abstract class NoteLocalDataSource {
  Future<List<NoteModel>> getAllNotes();
  Future<NoteModel?> getNoteById(String id);
  Future<void> saveNote(NoteModel note);
  Future<void> deleteNote(String id);
}

class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  final Database _db;
  static const _table = 'notes';

  NoteLocalDataSourceImpl(this._db);

  @override
  Future<List<NoteModel>> getAllNotes() async {
    try {
      final maps = await _db.query(_table, orderBy: 'updated_at DESC');
      return maps.map((m) => NoteModel.fromJson(m)).toList();
    } catch (e) {
      throw core_exceptions.DatabaseException('Failed to fetch notes: $e');
    }
  }

  @override
  Future<NoteModel?> getNoteById(String id) async {
    try {
      final maps = await _db.query(_table, where: 'id = ?', whereArgs: [id]);
      if (maps.isEmpty) return null;
      return NoteModel.fromJson(maps.first);
    } catch (e) {
      throw core_exceptions.DatabaseException('Failed to get note: $e');
    }
  }

  @override
  Future<void> saveNote(NoteModel note) async {
    try {
      await _db.insert(
        _table,
        note.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw core_exceptions.DatabaseException('Failed to save note: $e');
    }
  }

  @override
  Future<void> deleteNote(String id) async {
    try {
      await _db.delete(_table, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw core_exceptions.DatabaseException('Failed to delete note: $e');
    }
  }
}
