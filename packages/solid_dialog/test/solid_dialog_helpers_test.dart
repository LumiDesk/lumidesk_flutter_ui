import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solid_dialog/solid_dialog.dart';

import 'support/host.dart';

void main() {
  group('showSolidInfoDialog', () {
    testWidgets('renders one info action and closes when it is tapped', (
      tester,
    ) async {
      var finished = false;
      await pumpDialogHost(
        tester,
        (context) => TextButton(
          onPressed: () async {
            await showSolidInfoDialog(
              context: context,
              title: 'Heads up',
              message: 'Something worth knowing.',
              closeLabel: 'Got it',
            );
            finished = true;
          },
          child: const Text('Open'),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.byType(SolidDialog), findsOneWidget);
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Got it'));
      await tester.pumpAndSettle();

      expect(finished, isTrue);
      expect(find.byType(SolidDialog), findsNothing);
    });
  });

  group('showSolidTextInputDialog', () {
    testWidgets('trims the confirmed value and returns null on cancel', (
      tester,
    ) async {
      late BuildContext hostContext;
      String? entered;
      await pumpDialogHost(tester, (context) {
        hostContext = context;
        return TextButton(
          onPressed: () async {
            entered = await showSolidTextInputDialog(
              context: hostContext,
              title: 'Rename',
              label: 'Name',
            );
          },
          child: const Text('Open'),
        );
      });

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  New name  ');
      await tester.tap(find.widgetWithText(FilledButton, 'OK'));
      await tester.pumpAndSettle();
      expect(entered, 'New name');

      entered = 'unchanged';
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pumpAndSettle();
      expect(entered, isNull);
    });

    testWidgets('rejects empty text unless allowEmpty is true', (tester) async {
      late BuildContext hostContext;
      String? entered;
      var allowEmpty = false;
      await pumpDialogHost(tester, (context) {
        hostContext = context;
        return TextButton(
          onPressed: () async {
            entered = await showSolidTextInputDialog(
              context: hostContext,
              title: 'Filter',
              label: 'Keyword',
              allowEmpty: allowEmpty,
            );
          },
          child: const Text('Open'),
        );
      });

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.widgetWithText(FilledButton, 'OK'));
      await tester.pumpAndSettle();
      expect(entered, isNull);

      allowEmpty = true;
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'OK'));
      await tester.pumpAndSettle();
      expect(entered, '');
    });

    testWidgets('prefills initialValue and enforces maxLength', (tester) async {
      late BuildContext hostContext;
      String? entered;
      await pumpDialogHost(tester, (context) {
        hostContext = context;
        return TextButton(
          onPressed: () async {
            entered = await showSolidTextInputDialog(
              context: hostContext,
              title: 'Edit',
              label: 'Label',
              initialValue: 'Old',
              maxLength: 5,
            );
          },
          child: const Text('Open'),
        );
      });
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Old',
      );
      await tester.enterText(find.byType(TextField), 'Longer than five');
      await tester.tap(find.widgetWithText(FilledButton, 'OK'));
      await tester.pumpAndSettle();
      expect(entered, 'Longe');
    });
  });

  group('runWithSolidLoadingDialog', () {
    testWidgets('blocks barrier and back and closes after the task completes', (
      tester,
    ) async {
      final task = Completer<String>();
      Future<String>? pending;
      await pumpDialogHost(tester, (context) {
        return TextButton(
          onPressed: () {
            pending = runWithSolidLoadingDialog<String>(
              context: context,
              message: 'Working…',
              task: () => task.future,
            );
          },
          child: const Text('Open'),
        );
      });

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SolidDialog), findsOneWidget);
      expect(find.text('Working…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tapAt(const Offset(6, 6));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(SolidDialog), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(SolidDialog), findsOneWidget);

      task.complete('done');
      await tester.pump();
      await tester.pumpAndSettle();
      expect(await pending, 'done');
      expect(find.byType(SolidDialog), findsNothing);
    });

    testWidgets('shows a live progress message', (tester) async {
      final task = Completer<void>();
      final label = ValueNotifier<String>('Step 1');
      addTearDown(label.dispose);
      Future<void>? pending;
      await pumpDialogHost(tester, (context) {
        return TextButton(
          onPressed: () {
            pending = runWithSolidLoadingDialog<void>(
              context: context,
              progressMessage: label,
              task: () => task.future,
            );
          },
          child: const Text('Open'),
        );
      });

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Step 1'), findsOneWidget);

      label.value = 'Step 2';
      await tester.pump();
      expect(find.text('Step 2'), findsOneWidget);
      expect(find.text('Step 1'), findsNothing);

      task.complete();
      await tester.pump();
      await tester.pumpAndSettle();
      await pending;
      expect(find.byType(SolidDialog), findsNothing);
    });

    testWidgets('shows only a spinner when no message is provided', (
      tester,
    ) async {
      final task = Completer<void>();
      await pumpDialogHost(tester, (context) {
        return TextButton(
          onPressed: () {
            runWithSolidLoadingDialog<void>(
              context: context,
              task: () => task.future,
            );
          },
          child: const Text('Open'),
        );
      });
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final dialog = tester.widget<SolidDialog>(find.byType(SolidDialog));
      expect(dialog.title, isNull);
      expect(dialog.message, isNull);

      task.complete();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(SolidDialog), findsNothing);
    });

    testWidgets('closing by route identity keeps a page pushed meanwhile', (
      tester,
    ) async {
      final task = Completer<int>();
      late BuildContext hostContext;
      int? result;
      await pumpDialogHost(tester, (context) {
        hostContext = context;
        return TextButton(
          onPressed: () async {
            result = await runWithSolidLoadingDialog<int>(
              context: hostContext,
              message: 'Busy',
              task: () => task.future,
            );
          },
          child: const Text('Open'),
        );
      });
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      Navigator.of(hostContext).push<void>(
        MaterialPageRoute<void>(
          builder: (context) => const Scaffold(body: Text('Second page')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Second page'), findsOneWidget);

      task.complete(7);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(result, 7);
      expect(find.byType(SolidDialog), findsNothing);
      expect(find.text('Second page'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Second page'), findsNothing);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('removes the dialog and rethrows when the task fails', (
      tester,
    ) async {
      final task = Completer<void>();
      Future<void>? pending;
      await pumpDialogHost(tester, (context) {
        return TextButton(
          onPressed: () {
            pending = runWithSolidLoadingDialog<void>(
              context: context,
              message: 'Will fail',
              task: () => task.future,
            );
          },
          child: const Text('Open'),
        );
      });
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final expectation = expectLater(pending, throwsStateError);

      task.completeError(StateError('boom'));
      await expectation;
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byType(SolidDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('runWithSolidProgressDialog', () {
    testWidgets('shows label and percentage, supports cancel, then returns', (
      tester,
    ) async {
      final progress = ValueNotifier<SolidDialogProgress?>(
        const SolidDialogProgress(label: 'Packing', fraction: 0.4),
      );
      addTearDown(progress.dispose);
      final task = Completer<int>();
      late BuildContext hostContext;
      var cancelled = false;
      int? result;
      await pumpDialogHost(tester, (context) {
        hostContext = context;
        return TextButton(
          onPressed: () async {
            result = await runWithSolidProgressDialog<int>(
              context: hostContext,
              title: 'Backing up',
              progress: progress,
              onCancel: () => cancelled = true,
              task: () => task.future,
            );
          },
          child: const Text('Open'),
        );
      });

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Packing'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('Backing up'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
      await tester.pump();
      expect(cancelled, isTrue);
      expect(find.byType(SolidDialog), findsOneWidget);

      progress.value = const SolidDialogProgress(
        label: 'Finishing',
        fraction: 1,
      );
      await tester.pump();
      expect(find.text('Finishing'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);

      task.complete(42);
      await tester.pumpAndSettle();
      expect(result, 42);
      expect(find.byType(SolidDialog), findsNothing);
    });

    testWidgets(
      'hides percent and cancel action when they are not applicable',
      (tester) async {
        final progress = ValueNotifier<SolidDialogProgress?>(
          const SolidDialogProgress(label: 'Preparing'),
        );
        addTearDown(progress.dispose);
        final task = Completer<void>();
        late BuildContext hostContext;
        await pumpDialogHost(tester, (context) {
          hostContext = context;
          return TextButton(
            onPressed: () {
              runWithSolidProgressDialog<void>(
                context: hostContext,
                title: 'Please wait',
                progress: progress,
                task: () => task.future,
              );
            },
            child: const Text('Open'),
          );
        });
        await tester.tap(find.text('Open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Preparing'), findsOneWidget);
        expect(find.textContaining('%'), findsNothing);
        expect(
          find.descendant(
            of: find.byType(SolidDialog),
            matching: find.byType(TextButton),
          ),
          findsNothing,
        );
        expect(find.byType(LinearProgressIndicator), findsOneWidget);

        task.complete();
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.byType(SolidDialog), findsNothing);
      },
    );
  });
}
