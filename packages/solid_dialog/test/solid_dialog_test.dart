import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solid_dialog/solid_dialog.dart';

import 'support/host.dart';

void main() {
  Future<void> openConfirm(WidgetTester tester, BuildContext context) async {
    // The host button is the only "Open" text in these tests.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  testWidgets('confirm dialog renders the solid card and returns true', (
    tester,
  ) async {
    late BuildContext hostContext;
    bool? confirmed;
    await pumpDialogHost(tester, (context) {
      hostContext = context;
      return TextButton(
        onPressed: () async {
          confirmed = await showSolidConfirmDialog(
            context: hostContext,
            title: 'Delete account',
            message: 'This cannot be undone.',
            confirmLabel: 'Delete',
            destructive: true,
          );
        },
        child: const Text('Open'),
      );
    });

    await openConfirm(tester, hostContext);

    expect(find.byType(SolidDialog), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
    expect(find.text('This cannot be undone.'), findsOneWidget);
    final confirmButton = find.widgetWithText(FilledButton, 'Delete');
    expect(confirmButton, findsOneWidget);

    final card = dialogCardMaterial(tester);
    final shape = card.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(24));
    expect(card.color, isNotNull);
    expect(card.color!.a, 1.0, reason: 'dialog surfaces must stay opaque');

    await tester.tap(confirmButton);
    await tester.pumpAndSettle();

    expect(confirmed, isTrue);
    expect(find.byType(SolidDialog), findsNothing);
  });

  testWidgets('confirm dialog is false for cancel, barrier tap, and back', (
    tester,
  ) async {
    late BuildContext hostContext;
    bool? confirmed;
    await pumpDialogHost(tester, (context) {
      hostContext = context;
      return TextButton(
        onPressed: () async {
          confirmed = await showSolidConfirmDialog(
            context: hostContext,
            title: 'Discard changes?',
            message: 'Your edits will be lost.',
            confirmLabel: 'Discard',
            cancelLabel: 'Keep editing',
          );
        },
        child: const Text('Open'),
      );
    });

    // Cancel action.
    await openConfirm(tester, hostContext);
    await tester.tap(find.widgetWithText(TextButton, 'Keep editing'));
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);
    expect(find.byType(SolidDialog), findsNothing);

    // Barrier tap.
    confirmed = null;
    await openConfirm(tester, hostContext);
    await tester.tapAt(const Offset(6, 6));
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);
    expect(find.byType(SolidDialog), findsNothing);

    // System back.
    confirmed = null;
    await openConfirm(tester, hostContext);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(confirmed, isFalse);
    expect(find.byType(SolidDialog), findsNothing);

    // The dialog did not leave a trapped route behind.
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets('default action labels come from MaterialLocalizations', (
    tester,
  ) async {
    await pumpDialogHost(tester, (context) {
      return TextButton(
        onPressed: () => showSolidConfirmDialog(
          context: context,
          title: 'Continue?',
          message: 'Pick an action.',
        ),
        child: const Text('Open'),
      );
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'OK'), findsOneWidget);
  });

  testWidgets(
    'two actions share the row with equal widths, first on the left',
    (tester) async {
      await pumpDialogHost(tester, (context) {
        return TextButton(
          onPressed: () => showSolidConfirmDialog(
            context: context,
            title: 'Confirm',
            message: 'Continue?',
            confirmLabel: 'Confirm',
            cancelLabel: 'Cancel',
          ),
          child: const Text('Open'),
        );
      });
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final cancel = tester.getRect(find.widgetWithText(TextButton, 'Cancel'));
      final confirm = tester.getRect(
        find.widgetWithText(FilledButton, 'Confirm'),
      );
      expect(cancel.center.dy, closeTo(confirm.center.dy, 1));
      expect(cancel.width, closeTo(confirm.width, 2));
      expect(cancel.center.dx, lessThan(confirm.center.dx));
    },
  );

  testWidgets('a single action fills the row and three actions stack', (
    tester,
  ) async {
    late BuildContext hostContext;
    String? result;
    var showThree = false;
    await pumpDialogHost(tester, (context) {
      hostContext = context;
      return TextButton(
        onPressed: () async {
          result = await showSolidDialog<String>(
            context: hostContext,
            builder: (dialogContext) => SolidDialog(
              title: 'Choose',
              actions: showThree
                  ? <SolidDialogAction>[
                      SolidDialogAction(
                        label: 'Later',
                        onPressed: (context) =>
                            Navigator.of(context).pop('later'),
                      ),
                      SolidDialogAction(
                        label: 'Never',
                        onPressed: (context) =>
                            Navigator.of(context).pop('never'),
                      ),
                      SolidDialogAction(
                        label: 'Now',
                        kind: SolidDialogActionKind.primary,
                        onPressed: (context) =>
                            Navigator.of(context).pop('now'),
                      ),
                    ]
                  : <SolidDialogAction>[
                      SolidDialogAction(
                        label: 'Got it',
                        kind: SolidDialogActionKind.primary,
                        onPressed: (context) => Navigator.of(context).pop('ok'),
                      ),
                    ],
            ),
          );
        },
        child: const Text('Open'),
      );
    });

    // Single action.
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(SolidDialog),
            matching: find.byType(Material),
          )
          .first,
    );
    final single = tester.getRect(find.widgetWithText(FilledButton, 'Got it'));
    expect(single.width, closeTo(card.width - 40, 1));
    expect(single.center.dx, closeTo(card.center.dx, 1));
    await tester.tap(find.widgetWithText(FilledButton, 'Got it'));
    await tester.pumpAndSettle();
    expect(result, 'ok');

    // Three actions.
    showThree = true;
    result = null;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final later = tester.getRect(find.widgetWithText(TextButton, 'Later'));
    final never = tester.getRect(find.widgetWithText(TextButton, 'Never'));
    final now = tester.getRect(find.widgetWithText(FilledButton, 'Now'));
    expect(later.top, lessThan(never.top));
    expect(never.top, lessThan(now.top));
    expect(later.width, closeTo(now.width, 1));
    expect(later.center.dx, closeTo(now.center.dx, 1));

    await tester.tap(find.widgetWithText(FilledButton, 'Now'));
    await tester.pumpAndSettle();
    expect(result, 'now');
    expect(find.byType(SolidDialog), findsNothing);
  });

  testWidgets('action kinds map to the right buttons and can be disabled', (
    tester,
  ) async {
    const danger = Color(0xFFC2334F);
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF346EDB)),
      extensions: const <ThemeExtension<dynamic>>[
        SolidDialogThemeData(dangerColor: danger),
      ],
    );
    var pressed = '';
    await pumpDialogHost(tester, (context) {
      return TextButton(
        onPressed: () => showSolidDialog<void>(
          context: context,
          builder: (dialogContext) => SolidDialog(
            title: 'Kinds',
            actions: <SolidDialogAction>[
              SolidDialogAction(
                label: 'Secondary',
                onPressed: (_) => pressed = 'secondary',
              ),
              SolidDialogAction(
                label: 'Disabled',
                kind: SolidDialogActionKind.primary,
              ),
              SolidDialogAction(
                label: 'Danger text',
                kind: SolidDialogActionKind.destructiveText,
                onPressed: (_) => pressed = 'dangerText',
              ),
              SolidDialogAction(
                label: 'Danger',
                kind: SolidDialogActionKind.destructive,
                onPressed: (_) => pressed = 'danger',
              ),
            ],
          ),
        ),
        child: const Text('Open'),
      );
    }, theme: theme);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextButton, 'Secondary'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Danger text'), findsOneWidget);
    final disabled = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Disabled'),
    );
    expect(disabled.onPressed, isNull);

    final dangerButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Danger'),
    );
    expect(
      dangerButton.style?.backgroundColor?.resolve(<WidgetState>{}),
      danger,
    );
    final dangerText = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Danger text'),
    );
    expect(dangerText.style?.foregroundColor?.resolve(<WidgetState>{}), danger);

    await tester.tap(find.widgetWithText(TextButton, 'Danger text'));
    await tester.pump();
    expect(pressed, 'dangerText');
    await tester.tap(find.widgetWithText(FilledButton, 'Danger'));
    await tester.pump();
    expect(pressed, 'danger');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SolidDialog), findsNothing);
  });

  testWidgets('tone colors follow the theme extension in light and dark', (
    tester,
  ) async {
    const info = Color(0xFF1155AA);
    const warning = Color(0xFF8A5A00);
    const danger = Color(0xFFB02040);
    const extension = SolidDialogThemeData(
      infoColor: info,
      warningColor: warning,
      dangerColor: danger,
    );

    Future<void> verifyTone({
      required Brightness brightness,
      required SolidDialogTone tone,
      required IconData icon,
      required Color expected,
    }) async {
      final theme = ThemeData(
        useMaterial3: true,
        brightness: brightness,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF346EDB),
          brightness: brightness,
        ),
        extensions: const <ThemeExtension<dynamic>>[extension],
      );
      await pumpDialogHost(
        tester,
        (context) => TextButton(
          onPressed: () => showSolidDialog<void>(
            context: context,
            builder: (dialogContext) => SolidDialog(
              title: 'Tone',
              icon: icon,
              tone: tone,
              actions: <SolidDialogAction>[
                SolidDialogAction(
                  label: 'Close',
                  onPressed: (context) => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          child: const Text('Open'),
        ),
        theme: theme,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final iconWidget = tester.widget<Icon>(find.byIcon(icon));
      expect(iconWidget.color, expected);
      final circle = tester.widget<Container>(
        find
            .ancestor(of: find.byIcon(icon), matching: find.byType(Container))
            .first,
      );
      final decoration = circle.decoration! as BoxDecoration;
      expect(
        decoration.color,
        expected.withValues(alpha: brightness == Brightness.dark ? 0.2 : 0.1),
      );
      await tester.tap(find.widgetWithText(TextButton, 'Close'));
      await tester.pumpAndSettle();
    }

    await verifyTone(
      brightness: Brightness.light,
      tone: SolidDialogTone.warning,
      icon: Icons.warning_amber_rounded,
      expected: warning,
    );
    await verifyTone(
      brightness: Brightness.dark,
      tone: SolidDialogTone.danger,
      icon: Icons.delete_outline_rounded,
      expected: danger,
    );
    await verifyTone(
      brightness: Brightness.light,
      tone: SolidDialogTone.info,
      icon: Icons.info_outline_rounded,
      expected: info,
    );
    await verifyTone(
      brightness: Brightness.dark,
      tone: SolidDialogTone.neutral,
      icon: Icons.help_outline_rounded,
      expected: info,
    );
  });

  testWidgets('theme extension overrides surface, radius, width, and styles', (
    tester,
  ) async {
    const surface = Color(0xFFFAFBFD);
    const border = Color(0xFF112233);
    const titleStyle = TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      color: Color(0xFF102030),
    );
    const extension = SolidDialogThemeData(
      surfaceColor: surface,
      borderColor: border,
      titleStyle: titleStyle,
      panelBorderRadius: BorderRadius.all(Radius.circular(18)),
      actionBorderRadius: BorderRadius.all(Radius.circular(8)),
      maxWidth: 300,
      maxHeightFactor: 0.7,
    );
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF346EDB)),
      extensions: const <ThemeExtension<dynamic>>[extension],
    );
    await pumpDialogHost(
      tester,
      (context) => TextButton(
        onPressed: () => showSolidDialog<void>(
          context: context,
          builder: (dialogContext) => SolidDialog(
            title: 'Custom',
            message: 'Styled by the extension.',
            actions: <SolidDialogAction>[
              SolidDialogAction(
                label: 'Done',
                kind: SolidDialogActionKind.primary,
                onPressed: (context) => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        child: const Text('Open'),
      ),
      theme: theme,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final cardFinder = find
        .descendant(
          of: find.byType(SolidDialog),
          matching: find.byType(Material),
        )
        .first;
    final card = tester.widget<Material>(cardFinder);
    expect(card.color, surface);
    final shape = card.shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, const BorderRadius.all(Radius.circular(18)));
    expect(shape.side.color, border);
    expect(tester.widget<Text>(find.text('Custom')).style, titleStyle);
    expect(tester.getRect(cardFinder).width, closeTo(300, 1));
    final buttonShape =
        tester
                .widget<FilledButton>(find.widgetWithText(FilledButton, 'Done'))
                .style!
                .shape!
                .resolve(<WidgetState>{})!
            as RoundedRectangleBorder;
    expect(
      buttonShape.borderRadius,
      const BorderRadius.all(Radius.circular(8)),
    );
  });

  testWidgets('omitted theme values fall back to the Material color scheme', (
    tester,
  ) async {
    final theme = ThemeData(useMaterial3: true);
    final scheme = theme.colorScheme;
    await pumpDialogHost(
      tester,
      (context) => TextButton(
        onPressed: () => showSolidDialog<void>(
          context: context,
          builder: (dialogContext) => SolidDialog(
            title: 'Fallback',
            icon: Icons.warning_amber_rounded,
            tone: SolidDialogTone.warning,
            actions: <SolidDialogAction>[
              SolidDialogAction(
                label: 'Close',
                onPressed: (context) => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        child: const Text('Open'),
      ),
      theme: theme,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(dialogCardMaterial(tester).color, scheme.surfaceContainerHigh);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.warning_amber_rounded)).color,
      scheme.tertiary,
    );
    expect(
      tester
          .getRect(
            find
                .descendant(
                  of: find.byType(SolidDialog),
                  matching: find.byType(Material),
                )
                .first,
          )
          .width,
      closeTo(360, 1),
    );
  });

  testWidgets('long content scrolls inside the card', (tester) async {
    await pumpDialogHost(tester, (context) {
      return TextButton(
        onPressed: () => showSolidDialog<void>(
          context: context,
          builder: (dialogContext) => SolidDialog(
            title: 'Long content',
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 40, child: Text('Line $i')),
              ],
            ),
            actions: <SolidDialogAction>[
              SolidDialogAction(
                label: 'Close',
                onPressed: (context) => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        child: const Text('Open'),
      );
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    final card = tester.getRect(
      find
          .descendant(
            of: find.byType(SolidDialog),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(card.height, lessThanOrEqualTo(800 * 0.82 + 1));
    final before = tester.getTopLeft(find.text('Line 0')).dy;
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(find.text('Line 0')).dy;
    expect(after, lessThan(before - 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('view insets lift the card above the keyboard', (tester) async {
    await pumpDialogHost(tester, (context) {
      return TextButton(
        onPressed: () => showSolidConfirmDialog(
          context: context,
          title: 'Keyboard',
          message: 'The card should stay above the keyboard.',
          confirmLabel: 'OK',
          cancelLabel: 'Cancel',
        ),
        child: const Text('Open'),
      );
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final cardFinder = find
        .descendant(
          of: find.byType(SolidDialog),
          matching: find.byType(Material),
        )
        .first;
    final before = tester.getRect(cardFinder);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    final after = tester.getRect(cardFinder);

    expect(after.bottom, lessThanOrEqualTo(800 - 300));
    expect(after.top, lessThan(before.top - 100));
    expect(after.top, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
  });

  testWidgets('reduced motion removes the route transition', (tester) async {
    await pumpDialogHost(
      tester,
      (context) => TextButton(
        onPressed: () => showSolidDialog<void>(
          context: context,
          builder: (dialogContext) => SolidDialog(
            title: 'Reduced motion',
            actions: <SolidDialogAction>[
              SolidDialogAction(
                label: 'Close',
                onPressed: (context) => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        child: const Text('Open'),
      ),
      disableAnimations: true,
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump();

    final route = ModalRoute.of(tester.element(find.byType(SolidDialog)))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    final padding = tester.widget<AnimatedPadding>(
      find
          .descendant(
            of: find.byType(SolidDialog),
            matching: find.byType(AnimatedPadding),
          )
          .first,
    );
    expect(padding.duration, Duration.zero);
    expect(
      find.ancestor(
        of: find.byType(SolidDialog),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('default motion uses the documented transition durations', (
    tester,
  ) async {
    await pumpDialogHost(tester, (context) {
      return TextButton(
        onPressed: () => showSolidConfirmDialog(
          context: context,
          title: 'Motion',
          message: 'Default motion.',
          confirmLabel: 'OK',
          cancelLabel: 'Cancel',
        ),
        child: const Text('Open'),
      );
    });
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 12));

    final route = ModalRoute.of(tester.element(find.byType(SolidDialog)))!;
    expect(route.transitionDuration, const Duration(milliseconds: 170));
    expect(route.reverseTransitionDuration, const Duration(milliseconds: 140));
    await tester.pumpAndSettle();
  });

  testWidgets('actions mirror in right-to-left layouts', (tester) async {
    await pumpDialogHost(
      tester,
      (context) => TextButton(
        onPressed: () => showSolidConfirmDialog(
          context: context,
          title: 'Confirm',
          message: 'Continue?',
          confirmLabel: 'Confirm',
          cancelLabel: 'Cancel',
        ),
        child: const Text('Open'),
      ),
      textDirection: TextDirection.rtl,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final cancel = tester.getRect(find.widgetWithText(TextButton, 'Cancel'));
    final confirm = tester.getRect(
      find.widgetWithText(FilledButton, 'Confirm'),
    );
    expect(cancel.center.dx, greaterThan(confirm.center.dx));
    expect(cancel.center.dy, closeTo(confirm.center.dy, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('large text on a narrow screen does not overflow', (
    tester,
  ) async {
    await pumpDialogHost(
      tester,
      (context) => TextButton(
        onPressed: () => showSolidConfirmDialog(
          context: context,
          title: 'A rather long title that has to wrap on a narrow screen',
          message:
              'A longer explanation that wraps over several lines so the card '
              'has to grow while staying inside the available height.',
          confirmLabel: 'Delete everything',
          cancelLabel: 'Keep it for now',
          destructive: true,
        ),
        child: const Text('Open'),
      ),
      size: const Size(320, 640),
      textScaler: const TextScaler.linear(1.8),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.byType(SolidDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('barrierDismissible false keeps the dialog until an action', (
    tester,
  ) async {
    late BuildContext hostContext;
    String? result;
    await pumpDialogHost(tester, (context) {
      hostContext = context;
      return TextButton(
        onPressed: () async {
          result = await showSolidDialog<String>(
            context: hostContext,
            barrierDismissible: false,
            builder: (dialogContext) => SolidDialog(
              title: 'Must choose',
              actions: <SolidDialogAction>[
                SolidDialogAction(
                  label: 'Choose A',
                  kind: SolidDialogActionKind.primary,
                  onPressed: (context) => Navigator.of(context).pop('A'),
                ),
              ],
            ),
          );
        },
        child: const Text('Open'),
      );
    });
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(6, 6));
    await tester.pumpAndSettle();
    expect(result, isNull);
    expect(find.byType(SolidDialog), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Choose A'));
    await tester.pumpAndSettle();
    expect(result, 'A');
    expect(find.byType(SolidDialog), findsNothing);
  });

  testWidgets('dialog text fields stay visible on the card surface', (
    tester,
  ) async {
    final theme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF346EDB)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        SolidDialogThemeData(surfaceColor: Colors.white),
      ],
    );
    await pumpDialogHost(
      tester,
      (context) => TextButton(
        onPressed: () => showSolidDialog<void>(
          context: context,
          builder: (dialogContext) => SolidDialog(
            title: 'Input',
            content: const TextField(
              decoration: InputDecoration(labelText: 'Name'),
            ),
            actions: <SolidDialogAction>[
              SolidDialogAction(
                label: 'Close',
                onPressed: (context) => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        child: const Text('Open'),
      ),
      theme: theme,
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final fieldTheme = tester
        .widget<Theme>(find.byKey(const ValueKey<String>('solid_dialog_theme')))
        .data;
    final decoration = fieldTheme.inputDecorationTheme;
    expect(decoration.filled, isTrue);
    expect(decoration.fillColor, isNotNull);
    expect(
      decoration.fillColor,
      isNot(Colors.white),
      reason: 'the field fill must differ from the dialog surface',
    );
    final enabled = decoration.enabledBorder;
    expect(enabled, isA<OutlineInputBorder>());
    expect((enabled! as OutlineInputBorder).borderSide.color.a, greaterThan(0));
    final focused = decoration.focusedBorder! as OutlineInputBorder;
    expect(focused.borderSide.color, theme.colorScheme.primary);
    expect(focused.borderSide.width, 1.4);
  });

  group('SolidDialogThemeData', () {
    test('copyWith overrides only the given fields', () {
      const original = SolidDialogThemeData(
        surfaceColor: Color(0xFF111111),
        warningColor: Color(0xFF222222),
        maxWidth: 320,
      );
      final copy = original.copyWith(maxWidth: 280);
      expect(copy.maxWidth, 280);
      expect(copy.surfaceColor, original.surfaceColor);
      expect(copy.warningColor, original.warningColor);
      expect(original.maxWidth, 320);
    });

    test('lerp interpolates colors, sizes, and durations', () {
      const a = SolidDialogThemeData(
        surfaceColor: Color(0xFF000000),
        maxWidth: 300,
        transitionDuration: Duration(milliseconds: 100),
      );
      const b = SolidDialogThemeData(
        surfaceColor: Color(0xFFFFFFFF),
        maxWidth: 400,
        transitionDuration: Duration(milliseconds: 200),
      );
      final mid = a.lerp(b, 0.5);
      expect(mid.maxWidth, 350);
      expect(mid.surfaceColor, Color.lerp(a.surfaceColor, b.surfaceColor, 0.5));
      expect(mid.transitionDuration, const Duration(milliseconds: 150));
      expect(a.lerp(null, 0.5).surfaceColor, a.surfaceColor);
    });
  });
}
