import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solid_dialog/solid_dialog.dart';
import 'package:solid_dialog_example/main.dart';

void main() {
  testWidgets('example opens a confirm dialog and reports the result', (
    tester,
  ) async {
    await tester.pumpWidget(const SolidDialogExampleApp());

    await tester.tap(find.text('Confirm dialog'));
    await tester.pumpAndSettle();
    expect(find.byType(SolidDialog), findsOneWidget);
    expect(find.text('Save changes?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(find.byType(SolidDialog), findsNothing);
    expect(find.text('Last result: Confirmed'), findsOneWidget);
  });

  testWidgets('example opens the custom three-action dialog', (tester) async {
    await tester.pumpWidget(const SolidDialogExampleApp());

    await tester.tap(find.text('Custom dialog'));
    await tester.pumpAndSettle();
    expect(find.byType(SolidDialog), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'JSON'));
    await tester.pumpAndSettle();
    expect(find.text('Last result: Selected JSON'), findsOneWidget);
  });

  testWidgets('example text input returns the trimmed value', (tester) async {
    await tester.pumpWidget(const SolidDialogExampleApp());

    await tester.tap(find.text('Text input'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Monthly rent  ');
    await tester.tap(find.widgetWithText(FilledButton, 'Rename'));
    await tester.pumpAndSettle();

    expect(find.text('Last result: Renamed to "Monthly rent"'), findsOneWidget);
  });
}
