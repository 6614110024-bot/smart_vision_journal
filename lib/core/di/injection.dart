// lib/core/di/injection.dart
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:convert' show json;

import '../network/dio_client.dart';
import '../../data/datasources/local/note_local_datasource.dart';
import '../../data/datasources/local/settings_datasource.dart';
import '../../data/datasources/local/ai_cache_datasource.dart';
import '../../data/datasources/remote/remote_datasource.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/usecases/get_all_notes_usecase.dart';
import '../../domain/usecases/save_note_usecase.dart';
import '../../domain/usecases/delete_note_usecase.dart';
import '../../domain/usecases/summarize_text_usecase.dart';
import '../../domain/usecases/recognize_text_usecase.dart';
import '../../presentation/blocs/note_list/note_list_bloc.dart';
import '../../presentation/blocs/note_form/note_form_bloc.dart';
import '../../presentation/blocs/settings/settings_cubit.dart';
import '../../data/models/note_model.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // --- External ---
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  await Hive.initFlutter();
  final aiCacheBox = await Hive.openBox<String>('ai_cache');
  sl.registerSingleton(aiCacheBox);

  // --- Core ---
  sl.registerSingleton<DioClient>(DioClient());

  // --- Data Sources ---
  if (kIsWeb) {
    // Web: Use SharedPreferences for persistent storage
    sl.registerSingleton<NoteLocalDataSource>(
      SharedPreferencesNoteDataSource(sharedPreferences),
    );
  } else {
    // Mobile/Desktop: Use SQLite
    final db = await _initDatabase();
    sl.registerSingleton<Database>(db);
    sl.registerSingleton<NoteLocalDataSource>(
      NoteLocalDataSourceImpl(sl<Database>()),
    );
  }

  sl.registerSingleton<SettingsDataSource>(
    SettingsDataSourceImpl(sl<SharedPreferences>()),
  );
  sl.registerSingleton<AiCacheDataSource>(
    AiCacheDataSourceImpl(aiCacheBox),
  );
  sl.registerSingleton<GeminiRemoteDataSource>(
    GeminiRemoteDataSourceImpl(sl<DioClient>().dio),
  );

  // --- Repositories ---
  sl.registerSingleton<NoteRepository>(
    NoteRepositoryImpl(
      localDataSource: sl<NoteLocalDataSource>(),
    ),
  );
  sl.registerSingleton<AiRepository>(
    AiRepositoryImpl(
      remoteDataSource: sl<GeminiRemoteDataSource>(),
      cacheDataSource: sl<AiCacheDataSource>(),
    ),
  );

  // --- Use Cases ---
  sl.registerFactory(() => GetAllNotesUseCase(sl<NoteRepository>()));
  sl.registerFactory(() => SaveNoteUseCase(sl<NoteRepository>()));
  sl.registerFactory(() => DeleteNoteUseCase(sl<NoteRepository>()));
  sl.registerFactory(() => SummarizeTextUseCase(sl<AiRepository>()));
  sl.registerFactory(() => RecognizeTextUseCase());

  // --- BLoCs ---
  sl.registerFactory(
    () => NoteListBloc(
      getAllNotes: sl<GetAllNotesUseCase>(),
      deleteNote: sl<DeleteNoteUseCase>(),
    ),
  );
  sl.registerFactory(
    () => NoteFormBloc(
      saveNote: sl<SaveNoteUseCase>(),
      summarizeText: sl<SummarizeTextUseCase>(),
      recognizeText: sl<RecognizeTextUseCase>(),
    ),
  );
  sl.registerSingleton<SettingsCubit>(
    SettingsCubit(sl<SettingsDataSource>()),
  );
}

Future<Database> _initDatabase() async {
  final dbPath = await getDatabasesPath();
  return openDatabase(
    join(dbPath, 'smart_journal.db'),
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE notes (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          image_path TEXT,
          ai_summary TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          tags TEXT
        )
      ''');
    },
  );
}

/// SharedPreferences-based data source for web storage (using localStorage)
class SharedPreferencesNoteDataSource implements NoteLocalDataSource {
  final SharedPreferences _prefs;
  static const _notesKey = 'notes_list_';

  SharedPreferencesNoteDataSource(this._prefs);

  @override
  Future<void> deleteNote(String id) async {
    try {
      await _prefs.remove('$_notesKey$id');
    } catch (e) {
      throw Exception('Failed to delete note: $e');
    }
  }

  @override
  Future<List<NoteModel>> getAllNotes() async {
    try {
      final allKeys = _prefs.getKeys();
      final notes = <NoteModel>[];

      for (final key in allKeys) {
        if (key.startsWith(_notesKey)) {
          try {
            final jsonStr = _prefs.getString(key);
            if (jsonStr != null) {
              final jsonMap = json.decode(jsonStr) as Map<String, dynamic>;
              notes.add(NoteModel.fromJson(jsonMap));
            }
          } catch (e) {
            print('Error parsing note with key $key: $e');
            continue;
          }
        }
      }

      // Sort by timestamp descending
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return notes;
    } catch (e) {
      throw Exception('Failed to fetch notes: $e');
    }
  }

  @override
  Future<NoteModel?> getNoteById(String id) async {
    try {
      final jsonStr = _prefs.getString('$_notesKey$id');
      if (jsonStr == null) return null;

      final jsonMap = json.decode(jsonStr) as Map<String, dynamic>;
      return NoteModel.fromJson(jsonMap);
    } catch (e) {
      throw Exception('Failed to get note: $e');
    }
  }

  @override
  Future<void> saveNote(NoteModel note) async {
    try {
      final jsonStr = json.encode(note.toJson());
      await _prefs.setString('$_notesKey${note.id}', jsonStr);
    } catch (e) {
      throw Exception('Failed to save note: $e');
    }
  }
}

// Deprecated - replaced by SharedPreferencesNoteDataSource
// class HiveNoteLocalDataSource implements NoteLocalDataSource {
//   ...
// }
