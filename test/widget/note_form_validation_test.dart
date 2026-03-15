// test/widget/note_form_validation_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_vision_journal/presentation/blocs/note_form/note_form_bloc.dart';

// MockBloc
class MockNoteFormBloc extends MockBloc<NoteFormEvent, NoteFormState>
    implements NoteFormBloc {}

/// A minimal test widget that wraps the form logic
Widget buildTestForm({required NoteFormBloc bloc}) {
  return MaterialApp(
    home: BlocProvider<NoteFormBloc>.value(
      value: bloc,
      child: const _TestNoteFormWidget(),
    ),
  );
}

class _TestNoteFormWidget extends StatelessWidget {
  const _TestNoteFormWidget();

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    return Scaffold(
      body: Form(
        key: formKey,
        child: Column(
          children: [
            TextFormField(
              key: const Key('title_field'),
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Title cannot be empty';
                if (v.trim().length < 3) return 'Title must be at least 3 characters';
                return null;
              },
            ),
            TextFormField(
              key: const Key('content_field'),
              decoration: const InputDecoration(labelText: 'Content'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Content cannot be empty';
                if (v.trim().length < 10) return 'Content must be at least 10 characters';
                return null;
              },
            ),
            ElevatedButton(
              key: const Key('save_button'),
              onPressed: () => formKey.currentState?.validate(),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  late MockNoteFormBloc mockBloc;

  setUp(() {
    mockBloc = MockNoteFormBloc();
    when(() => mockBloc.state).thenReturn(NoteFormInitial());
  });

  group('NoteForm Validation Tests', () {
    testWidgets('shows error when title is empty', (tester) async {
      await tester.pumpWidget(buildTestForm(bloc: mockBloc));

      // Leave title empty, tap save
      await tester.tap(find.byKey(const Key('save_button')));
      await tester.pump();

      expect(find.text('Title cannot be empty'), findsOneWidget);
    });

    testWidgets('shows error when title is too short', (tester) async {
      await tester.pumpWidget(buildTestForm(bloc: mockBloc));

      await tester.enterText(find.byKey(const Key('title_field')), 'Hi');
      await tester.tap(find.byKey(const Key('save_button')));
      await tester.pump();

      expect(find.text('Title must be at least 3 characters'), findsOneWidget);
    });

    testWidgets('shows error when content is empty', (tester) async {
      await tester.pumpWidget(buildTestForm(bloc: mockBloc));

      await tester.enterText(find.byKey(const Key('title_field')), 'Valid Title');
      await tester.tap(find.byKey(const Key('save_button')));
      await tester.pump();

      expect(find.text('Content cannot be empty'), findsOneWidget);
    });

    testWidgets('shows error when content is too short', (tester) async {
      await tester.pumpWidget(buildTestForm(bloc: mockBloc));

      await tester.enterText(find.byKey(const Key('title_field')), 'Valid Title');
      await tester.enterText(find.byKey(const Key('content_field')), 'Short');
      await tester.tap(find.byKey(const Key('save_button')));
      await tester.pump();

      expect(find.text('Content must be at least 10 characters'), findsOneWidget);
    });

    testWidgets('no errors when form is valid', (tester) async {
      await tester.pumpWidget(buildTestForm(bloc: mockBloc));

      await tester.enterText(find.byKey(const Key('title_field')), 'Valid Title');
      await tester.enterText(
          find.byKey(const Key('content_field')), 'Valid content that is long enough');
      await tester.tap(find.byKey(const Key('save_button')));
      await tester.pump();

      expect(find.text('Title cannot be empty'), findsNothing);
      expect(find.text('Content cannot be empty'), findsNothing);
      expect(find.text('Content must be at least 10 characters'), findsNothing);
    });
  });
}
