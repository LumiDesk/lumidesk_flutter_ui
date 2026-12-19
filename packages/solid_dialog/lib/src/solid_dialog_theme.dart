import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Visual styling for [SolidDialog] and the helper dialogs in this package.
///
/// Install an instance as a [ThemeExtension] on [ThemeData.extensions]. Every
/// field is optional; omitted values are resolved from the surrounding
/// Material theme, so a plain `ThemeData` already produces a complete look.
///
/// ```dart
/// ThemeData(
///   colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
///   extensions: const <ThemeExtension<dynamic>>[
///     SolidDialogThemeData(
///       panelBorderRadius: BorderRadius.all(Radius.circular(24)),
///       warningColor: Color(0xFFB26A00),
///     ),
///   ],
/// )
/// ```
///
/// Only opaque surfaces are supported. The dialog never blurs or refracts the
/// content behind it.
@immutable
class SolidDialogThemeData extends ThemeExtension<SolidDialogThemeData> {
  const SolidDialogThemeData({
    this.surfaceColor,
    this.borderColor,
    this.infoColor,
    this.warningColor,
    this.dangerColor,
    this.inputFillColor,
    this.inputBorderColor,
    this.barrierColor,
    this.titleStyle,
    this.messageStyle,
    this.actionTextStyle,
    this.panelBorderRadius,
    this.actionBorderRadius,
    this.inputBorderRadius,
    this.maxWidth,
    this.maxHeightFactor,
    this.transitionDuration,
    this.reverseTransitionDuration,
  });

  /// Opaque background of the dialog card. Defaults to
  /// `ColorScheme.surfaceContainerHigh`.
  final Color? surfaceColor;

  /// Hairline color around the dialog card. Defaults to `onSurface` at 8%
  /// opacity.
  final Color? borderColor;

  /// Color of the status icon for [SolidDialogTone.neutral] and
  /// [SolidDialogTone.info]. Defaults to `ColorScheme.primary`.
  final Color? infoColor;

  /// Color of the status icon for [SolidDialogTone.warning]. Defaults to
  /// `ColorScheme.tertiary`.
  final Color? warningColor;

  /// Color of the status icon for [SolidDialogTone.danger] and of destructive
  /// actions. Defaults to `ColorScheme.error`.
  final Color? dangerColor;

  /// Fill color of [TextField]s shown inside a dialog. It must differ from
  /// [surfaceColor] so unfocused fields stay visible on the card. Defaults to
  /// `ColorScheme.surfaceContainerHighest`.
  final Color? inputFillColor;

  /// Enabled border color of text fields inside a dialog. Defaults to
  /// `ColorScheme.outlineVariant`.
  final Color? inputBorderColor;

  /// Modal barrier color. Defaults to black at 46% opacity.
  final Color? barrierColor;

  /// Overrides the dialog title style. Defaults to `titleMedium` with a
  /// 18sp weight-800 treatment.
  final TextStyle? titleStyle;

  /// Overrides the dialog message style. Defaults to `bodyMedium` with 1.5
  /// line height and 66% `onSurface`.
  final TextStyle? messageStyle;

  /// Overrides the action label style. Defaults to `labelLarge` at 15sp with
  /// weight 700.
  final TextStyle? actionTextStyle;

  /// Corner radius of the dialog card. Defaults to 24dp.
  final BorderRadius? panelBorderRadius;

  /// Corner radius of dialog action buttons. Defaults to 12dp.
  final BorderRadius? actionBorderRadius;

  /// Corner radius of text fields inside a dialog. Defaults to 12dp.
  final BorderRadius? inputBorderRadius;

  /// Maximum width of the dialog card. Defaults to 360dp.
  final double? maxWidth;

  /// Maximum height of the dialog card as a fraction of the screen height.
  /// Defaults to 0.82.
  final double? maxHeightFactor;

  /// Forward transition duration. Defaults to 170ms.
  final Duration? transitionDuration;

  /// Reverse transition duration. Defaults to 140ms.
  final Duration? reverseTransitionDuration;

  /// Reads the installed dialog theme, or an empty override set when none is
  /// installed.
  static SolidDialogThemeData of(BuildContext context) =>
      Theme.of(context).extension<SolidDialogThemeData>() ??
      const SolidDialogThemeData();

  @override
  SolidDialogThemeData copyWith({
    Color? surfaceColor,
    Color? borderColor,
    Color? infoColor,
    Color? warningColor,
    Color? dangerColor,
    Color? inputFillColor,
    Color? inputBorderColor,
    Color? barrierColor,
    TextStyle? titleStyle,
    TextStyle? messageStyle,
    TextStyle? actionTextStyle,
    BorderRadius? panelBorderRadius,
    BorderRadius? actionBorderRadius,
    BorderRadius? inputBorderRadius,
    double? maxWidth,
    double? maxHeightFactor,
    Duration? transitionDuration,
    Duration? reverseTransitionDuration,
  }) {
    return SolidDialogThemeData(
      surfaceColor: surfaceColor ?? this.surfaceColor,
      borderColor: borderColor ?? this.borderColor,
      infoColor: infoColor ?? this.infoColor,
      warningColor: warningColor ?? this.warningColor,
      dangerColor: dangerColor ?? this.dangerColor,
      inputFillColor: inputFillColor ?? this.inputFillColor,
      inputBorderColor: inputBorderColor ?? this.inputBorderColor,
      barrierColor: barrierColor ?? this.barrierColor,
      titleStyle: titleStyle ?? this.titleStyle,
      messageStyle: messageStyle ?? this.messageStyle,
      actionTextStyle: actionTextStyle ?? this.actionTextStyle,
      panelBorderRadius: panelBorderRadius ?? this.panelBorderRadius,
      actionBorderRadius: actionBorderRadius ?? this.actionBorderRadius,
      inputBorderRadius: inputBorderRadius ?? this.inputBorderRadius,
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeightFactor: maxHeightFactor ?? this.maxHeightFactor,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      reverseTransitionDuration:
          reverseTransitionDuration ?? this.reverseTransitionDuration,
    );
  }

  @override
  SolidDialogThemeData lerp(
    covariant ThemeExtension<SolidDialogThemeData>? other,
    double t,
  ) {
    if (other is! SolidDialogThemeData) {
      return this;
    }
    return SolidDialogThemeData(
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t),
      borderColor: Color.lerp(borderColor, other.borderColor, t),
      infoColor: Color.lerp(infoColor, other.infoColor, t),
      warningColor: Color.lerp(warningColor, other.warningColor, t),
      dangerColor: Color.lerp(dangerColor, other.dangerColor, t),
      inputFillColor: Color.lerp(inputFillColor, other.inputFillColor, t),
      inputBorderColor: Color.lerp(inputBorderColor, other.inputBorderColor, t),
      barrierColor: Color.lerp(barrierColor, other.barrierColor, t),
      titleStyle: TextStyle.lerp(titleStyle, other.titleStyle, t),
      messageStyle: TextStyle.lerp(messageStyle, other.messageStyle, t),
      actionTextStyle: TextStyle.lerp(
        actionTextStyle,
        other.actionTextStyle,
        t,
      ),
      panelBorderRadius: BorderRadius.lerp(
        panelBorderRadius,
        other.panelBorderRadius,
        t,
      ),
      actionBorderRadius: BorderRadius.lerp(
        actionBorderRadius,
        other.actionBorderRadius,
        t,
      ),
      inputBorderRadius: BorderRadius.lerp(
        inputBorderRadius,
        other.inputBorderRadius,
        t,
      ),
      maxWidth: ui.lerpDouble(maxWidth, other.maxWidth, t),
      maxHeightFactor: ui.lerpDouble(maxHeightFactor, other.maxHeightFactor, t),
      transitionDuration: _lerpDuration(
        transitionDuration,
        other.transitionDuration,
        t,
      ),
      reverseTransitionDuration: _lerpDuration(
        reverseTransitionDuration,
        other.reverseTransitionDuration,
        t,
      ),
    );
  }
}

Duration? _lerpDuration(Duration? a, Duration? b, double t) {
  if (a == null) {
    return b == null ? null : b * t;
  }
  if (b == null) {
    return a * (1 - t);
  }
  return a + (b - a) * t;
}

/// Fully resolved values used by the internal dialog widgets and routes.
///
/// This type is intentionally not exported from the package's public library.
class ResolvedSolidDialogTheme {
  const ResolvedSolidDialogTheme({
    required this.surfaceColor,
    required this.borderColor,
    required this.infoColor,
    required this.warningColor,
    required this.dangerColor,
    required this.inputFillColor,
    required this.inputBorderColor,
    required this.barrierColor,
    required this.titleStyle,
    required this.messageStyle,
    required this.actionTextStyle,
    required this.panelBorderRadius,
    required this.actionBorderRadius,
    required this.inputBorderRadius,
    required this.maxWidth,
    required this.maxHeightFactor,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    required this.brightness,
  });

  factory ResolvedSolidDialogTheme.of(BuildContext context) {
    final materialTheme = Theme.of(context);
    final scheme = materialTheme.colorScheme;
    final extension = SolidDialogThemeData.of(context);
    final titleStyle =
        extension.titleStyle ??
        materialTheme.textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ) ??
        const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        );
    final messageStyle =
        extension.messageStyle ??
        materialTheme.textTheme.bodyMedium?.copyWith(
          height: 1.5,
          color: scheme.onSurface.withValues(alpha: 0.66),
        ) ??
        TextStyle(height: 1.5, color: scheme.onSurface.withValues(alpha: 0.66));
    final actionTextStyle =
        extension.actionTextStyle ??
        materialTheme.textTheme.labelLarge?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ) ??
        const TextStyle(fontSize: 15, fontWeight: FontWeight.w700);

    return ResolvedSolidDialogTheme(
      surfaceColor: extension.surfaceColor ?? scheme.surfaceContainerHigh,
      borderColor:
          extension.borderColor ?? scheme.onSurface.withValues(alpha: 0.08),
      infoColor: extension.infoColor ?? scheme.primary,
      warningColor: extension.warningColor ?? scheme.tertiary,
      dangerColor: extension.dangerColor ?? scheme.error,
      inputFillColor:
          extension.inputFillColor ?? scheme.surfaceContainerHighest,
      inputBorderColor: extension.inputBorderColor ?? scheme.outlineVariant,
      barrierColor:
          extension.barrierColor ?? Colors.black.withValues(alpha: 0.46),
      titleStyle: titleStyle,
      messageStyle: messageStyle,
      actionTextStyle: actionTextStyle,
      panelBorderRadius:
          extension.panelBorderRadius ?? BorderRadius.circular(24),
      actionBorderRadius:
          extension.actionBorderRadius ?? BorderRadius.circular(12),
      inputBorderRadius:
          extension.inputBorderRadius ?? BorderRadius.circular(12),
      maxWidth: extension.maxWidth ?? 360,
      maxHeightFactor: extension.maxHeightFactor ?? 0.82,
      transitionDuration:
          extension.transitionDuration ?? const Duration(milliseconds: 170),
      reverseTransitionDuration:
          extension.reverseTransitionDuration ??
          const Duration(milliseconds: 140),
      brightness: materialTheme.brightness,
    );
  }

  final Color surfaceColor;
  final Color borderColor;
  final Color infoColor;
  final Color warningColor;
  final Color dangerColor;
  final Color inputFillColor;
  final Color inputBorderColor;
  final Color barrierColor;
  final TextStyle titleStyle;
  final TextStyle messageStyle;
  final TextStyle actionTextStyle;
  final BorderRadius panelBorderRadius;
  final BorderRadius actionBorderRadius;
  final BorderRadius inputBorderRadius;
  final double maxWidth;
  final double maxHeightFactor;
  final Duration transitionDuration;
  final Duration reverseTransitionDuration;
  final Brightness brightness;

  bool get isDark => brightness == Brightness.dark;
}
