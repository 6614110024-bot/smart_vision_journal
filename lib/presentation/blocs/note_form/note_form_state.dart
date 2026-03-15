// lib/presentation/blocs/note_form/note_form_state.dart
part of 'note_form_bloc.dart';

abstract class NoteFormState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NoteFormInitial extends NoteFormState {}
class NoteFormSaving extends NoteFormState {}
class NoteFormSaved extends NoteFormState {}
class NoteFormSummarizing extends NoteFormState {}
class NoteFormRecognizing extends NoteFormState {}

class NoteFormSummarized extends NoteFormState {
  final String summary;
  NoteFormSummarized(this.summary);
  @override
  List<Object?> get props => [summary];
}

class NoteFormTextRecognized extends NoteFormState {
  final String text;
  NoteFormTextRecognized(this.text);
  @override
  List<Object?> get props => [text];
}

class NoteFormError extends NoteFormState {
  final String message;
  NoteFormError(this.message);
  @override
  List<Object?> get props => [message];
}
