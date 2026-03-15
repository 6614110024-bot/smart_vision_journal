// lib/presentation/blocs/note_list/note_list_event.dart
part of 'note_list_bloc.dart';

abstract class NoteListEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadNotesEvent extends NoteListEvent {}

class DeleteNoteEvent extends NoteListEvent {
  final String id;
  DeleteNoteEvent(this.id);
  @override
  List<Object?> get props => [id];
}
