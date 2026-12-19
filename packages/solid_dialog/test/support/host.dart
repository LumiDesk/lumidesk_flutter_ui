import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solid_dialog/solid_dialog.dart';

/// Pumps a minimal Material host for dialog tests.
///
/// [builder] is placed inside a centered [Builder] under a [Scaffold], so it
/// receives a context below the [Navigator] (and therefore below any text
/// direction / text scale overrides applied through the app builder).
Future<void> pumpDialogHost(
  WidgetTester tester,
  Widget Function(BuildContext context) builder, {
  ThemeData? theme,
  Size size = const Size(414, 800),
  TextScaler textScaler = TextScaler.noScaling,
  TextDirection? textDirection,
  bool disableAnimations = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme ?? ThemeData(useMaterial3: true),
      builder: (context, child) {
        var result = child!;
        result = MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: textScaler,
            disableAnimations: disableAnimations,
          ),
          child: result,
        );
        if (textDirection != null) {
          result = Directionality(textDirection: textDirection, child: result);
        }
        return result;
      },
      home: Scaffold(
        body: Center(child: Builder(builder: builder)),
      ),
    ),
  );
}

/// The card [Material] painted by the dialog, found below a [SolidDialog].
Material dialogCardMaterial(WidgetTester tester) {
  return tester.widget<Material>(
    find
        .descendant(
          of: find.byType(SolidDialog),
          matching: find.byType(Material),
        )
        .first,
  );
}
