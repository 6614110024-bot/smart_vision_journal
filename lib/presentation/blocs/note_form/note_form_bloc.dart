// lib/presentation/blocs/note_form/note_form_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/note.dart';
import '../../../domain/usecases/save_note_usecase.dart';
import '../../../domain/usecases/summarize_text_usecase.dart';
import '../../../domain/usecases/recognize_text_usecase.dart';

part 'note_form_event.dart';
part 'note_form_state.dart';

class NoteFormBloc extends Bloc<NoteFormEvent, NoteFormState> {
  final SaveNoteUseCase saveNote;
  final SummarizeTextUseCase summarizeText;
  final RecognizeTextUseCase recognizeText;

  NoteFormBloc({
    required this.saveNote,
    required this.summarizeText,
    required this.recognizeText,
  }) : super(NoteFormInitial()) {
    on<SaveNoteFormEvent>(_onSaveNote);
    on<SummarizeTextEvent>(_onSummarize);
    on<RecognizeImageTextEvent>(_onRecognizeText);
  }

  Future<void> _onSaveNote(
      SaveNoteFormEvent event, Emitter<NoteFormState> emit) async {
    emit(NoteFormSaving());
    final result = await saveNote(event.note);
    result.fold(
      (f) => emit(NoteFormError(f.message)),
      (_) => emit(NoteFormSaved()),
    );
  }

  Future<void> _onSummarize(
      SummarizeTextEvent event, Emitter<NoteFormState> emit) async {
    emit(NoteFormSummarizing());
    final result = await summarizeText(event.text);
    result.fold(
      (f) => emit(NoteFormError(f.message)),
      (summary) => emit(NoteFormSummarized(summary)),
    );
  }

  Future<void> _onRecognizeText(
      RecognizeImageTextEvent event, Emitter<NoteFormState> emit) async {
    emit(NoteFormRecognizing());
    final result = await recognizeText(event.imagePath);
    result.fold(
      (f) => emit(NoteFormError(f.message)),
      (text) => emit(NoteFormTextRecognized(text)),
    );
  }
}
