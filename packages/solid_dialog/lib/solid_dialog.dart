/// Polished, opaque-surface dialogs for Flutter.
///
/// The package provides a self-drawn dialog shell ([SolidDialog]), a
/// [ThemeExtension] for matching an app's design tokens
/// ([SolidDialogThemeData]), and helpers for the most common dialog flows:
/// confirmation, information, single-line text input, blocking loading, and
/// determinate or indeterminate progress.
///
/// Consumers only need to import this library:
///
/// ```dart
/// import 'package:solid_dialog/solid_dialog.dart';
/// ```
library;

export 'src/solid_dialog.dart';
export 'src/solid_dialog_helpers.dart';
export 'src/solid_dialog_theme.dart' show SolidDialogThemeData;
