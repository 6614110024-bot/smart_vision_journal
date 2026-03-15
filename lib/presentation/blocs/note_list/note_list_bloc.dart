// lib/presentation/blocs/note_list/note_list_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/note.dart';
import '../../../domain/usecases/get_all_notes_usecase.dart';
import '../../../domain/usecases/delete_note_usecase.dart';

part 'note_list_event.dart';
part 'note_list_state.dart';

class NoteListBloc extends Bloc<NoteListEvent, NoteListState> {
  final GetAllNotesUseCase getAllNotes;
  final DeleteNoteUseCase deleteNote;

  NoteListBloc({required this.getAllNotes, required this.deleteNote})
      : super(NoteListInitial()) {
    on<LoadNotesEvent>(_onLoadNotes);
    on<DeleteNoteEvent>(_onDeleteNote);
  }

  Future<void> _onLoadNotes(
      LoadNotesEvent event, Emitter<NoteListState> emit) async {
    emit(NoteListLoading());
    final result = await getAllNotes();
    result.fold(
      (failure) => emit(NoteListError(failure.message)),
      (notes) => emit(NoteListLoaded(notes)),
    );
  }

  Future<void> _onDeleteNote(
      DeleteNoteEvent event, Emitter<NoteListState> emit) async {
    final result = await deleteNote(event.id);
    result.fold(
      (failure) => emit(NoteListError(failure.message)),
      (_) => add(LoadNotesEvent()),
    );
  }
}
