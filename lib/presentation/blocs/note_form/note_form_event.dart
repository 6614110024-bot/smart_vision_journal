// lib/presentation/blocs/note_form/note_form_event.dart
part of 'note_form_bloc.dart';

abstract class NoteFormEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SaveNoteFormEvent extends NoteFormEvent {
  final Note note;
  SaveNoteFormEvent(this.note);
  @override
  List<Object?> get props => [note];
}

class SummarizeTextEvent extends NoteFormEvent {
  final String text;
  SummarizeTextEvent(this.text);
  @override
  List<Object?> get props => [text];
}

class RecognizeImageTextEvent extends NoteFormEvent {
  final String imagePath;
  RecognizeImageTextEvent(this.imagePath);
  @override
  List<Object?> get props => [imagePath];
}
