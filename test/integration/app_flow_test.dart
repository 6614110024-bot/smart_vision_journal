// test/integration/app_flow_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:smart_vision_journal/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End App Flow', () {
    testWidgets(
      'Open app → Add new note → Save → Note appears in list',
      (WidgetTester tester) async {
        // Launch app
        app.main();
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify home page is shown
        expect(find.text('Smart Vision Journal'), findsOneWidget);

        // Tap FAB to open new note form
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();

        // Verify form page is open
        expect(find.text('New Note'), findsOneWidget);

        // Enter title
        await tester.enterText(
          find.byKey(const Key('title_field')),
          'Integration Test Note',
        );

        // Enter content
        await tester.enterText(
          find.byKey(const Key('content_field')),
          'This is content added by the integration test run.',
        );

        // Tap save icon
        await tester.tap(find.byIcon(Icons.save));
        await tester.pumpAndSettle(const Duration(seconds: 2));

        // Verify we're back on home and note appears
        expect(find.text('Smart Vision Journal'), findsOneWidget);
        expect(find.text('Integration Test Note'), findsOneWidget);
      },
    );
  });
}
