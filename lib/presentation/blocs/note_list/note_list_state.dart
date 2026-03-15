// lib/presentation/blocs/note_list/note_list_state.dart
part of 'note_list_bloc.dart';

abstract class NoteListState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NoteListInitial extends NoteListState {}

class NoteListLoading extends NoteListState {}

class NoteListLoaded extends NoteListState {
  final List<Note> notes;
  NoteListLoaded(this.notes);
  @override
  List<Object?> get props => [notes];
}

class NoteListError extends NoteListState {
  final String message;
  NoteListError(this.message);
  @override
  List<Object?> get props => [message];
}
