// test/unit/note_list_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_vision_journal/core/error/failures.dart';
import 'package:smart_vision_journal/domain/entities/note.dart';
import 'package:smart_vision_journal/domain/usecases/delete_note_usecase.dart';
import 'package:smart_vision_journal/domain/usecases/get_all_notes_usecase.dart';
import 'package:smart_vision_journal/presentation/blocs/note_list/note_list_bloc.dart';

// Mocks
class MockGetAllNotesUseCase extends Mock implements GetAllNotesUseCase {}
class MockDeleteNoteUseCase extends Mock implements DeleteNoteUseCase {}

void main() {
  late MockGetAllNotesUseCase mockGetAllNotes;
  late MockDeleteNoteUseCase mockDeleteNote;
  late NoteListBloc bloc;

  final tNote = Note(
    id: 'test-id',
    title: 'Test Note',
    content: 'Test content for testing',
    createdAt: DateTime(2024, 1, 1),
    updatedAt: DateTime(2024, 1, 1),
  );

  setUp(() {
    mockGetAllNotes = MockGetAllNotesUseCase();
    mockDeleteNote = MockDeleteNoteUseCase();
    bloc = NoteListBloc(
      getAllNotes: mockGetAllNotes,
      deleteNote: mockDeleteNote,
    );
  });

  tearDown(() => bloc.close());

  group('NoteListBloc', () {
    test('initial state is NoteListInitial', () {
      expect(bloc.state, isA<NoteListInitial>());
    });

    blocTest<NoteListBloc, NoteListState>(
      'emits [Loading, Loaded] when LoadNotesEvent succeeds',
      build: () {
        when(() => mockGetAllNotes()).thenAnswer((_) async => Right([tNote]));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadNotesEvent()),
      expect: () => [
        isA<NoteListLoading>(),
        isA<NoteListLoaded>(),
      ],
      verify: (_) {
        verify(() => mockGetAllNotes()).called(1);
      },
    );

    blocTest<NoteListBloc, NoteListState>(
      'emits [Loading, Error] when LoadNotesEvent fails',
      build: () {
        when(() => mockGetAllNotes()).thenAnswer(
          (_) async => const Left(DatabaseFailure('DB error')),
        );
        return bloc;
      },
      act: (bloc) => bloc.add(LoadNotesEvent()),
      expect: () => [
        isA<NoteListLoading>(),
        isA<NoteListError>(),
      ],
    );

    blocTest<NoteListBloc, NoteListState>(
      'NoteListLoaded contains correct notes',
      build: () {
        when(() => mockGetAllNotes())
            .thenAnswer((_) async => Right([tNote]));
        return bloc;
      },
      act: (bloc) => bloc.add(LoadNotesEvent()),
      expect: () => [
        isA<NoteListLoading>(),
        NoteListLoaded([tNote]),
      ],
    );

    blocTest<NoteListBloc, NoteListState>(
      'emits Loading then Loaded after DeleteNoteEvent succeeds',
      build: () {
        when(() => mockDeleteNote(any()))
            .thenAnswer((_) async => const Right(unit));
        when(() => mockGetAllNotes()).thenAnswer((_) async => const Right([]));
        return bloc;
      },
      act: (bloc) => bloc.add(DeleteNoteEvent('test-id')),
      expect: () => [
        isA<NoteListLoading>(),
        isA<NoteListLoaded>(),
      ],
    );
  });
}
