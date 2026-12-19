import 'package:flutter/material.dart';

import 'solid_dialog_theme.dart';

/// Semantic tone of a [SolidDialog]'s optional status icon.
enum SolidDialogTone {
  /// No semantic emphasis; uses the same accent as [info].
  neutral,

  /// Informational emphasis; uses the theme's info color.
  info,

  /// Warning emphasis; uses the theme's warning color.
  warning,

  /// Destructive emphasis; uses the theme's danger color.
  danger,
}

/// Visual hierarchy of a [SolidDialogAction].
enum SolidDialogActionKind {
  /// Secondary action: a tonal text button (cancel, close, later).
  secondary,

  /// Primary action: a filled button in the ambient primary color.
  primary,

  /// Destructive primary action: a filled button in the danger color
  /// (delete, clear, reset).
  destructive,

  /// Destructive action that must not compete with the primary action: a tonal
  /// text button with danger-colored text (discard without saving).
  destructiveText,
}

/// One action button of a [SolidDialog].
///
/// The callback receives the dialog's own [BuildContext]. Callers close the
/// dialog and deliver its result themselves, usually with
/// `Navigator.of(dialogContext).pop(result)`.
class SolidDialogAction {
  const SolidDialogAction({
    required this.label,
    this.onPressed,
    this.kind = SolidDialogActionKind.secondary,
  });

  /// Button text. It is shown verbatim; localize it before passing it in.
  final String label;

  /// Invoked when the button is tapped. A `null` callback disables the button.
  final void Function(BuildContext dialogContext)? onPressed;

  /// Visual hierarchy of the button.
  final SolidDialogActionKind kind;
}

/// The opaque, self-drawn dialog card used by every helper in this package.
///
/// [SolidDialog] renders only the card; push it with [showSolidDialog] (or any
/// of the helper functions) instead of embedding it in a page. The card:
///
/// * has a solid surface, a hairline border, and a rounded outline;
/// * shows an optional status [icon] in a tinted circle next to the [title],
///   colored according to [tone];
/// * scrolls the header, [message], and [content] together when they are
///   taller than the available height, and lifts above the keyboard when the
///   view insets grow;
/// * lays out one action full-width, two actions side by side with equal
///   widths at normal text sizes, and actions in a full-width vertical stack
///   when there are three or more of them or the text scale is large.
///
/// Visual values come from [SolidDialogThemeData] and fall back to the ambient
/// Material theme. [SolidDialog] never paints a translucent or blurred surface.
class SolidDialog extends StatelessWidget {
  const SolidDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    this.icon,
    this.tone = SolidDialogTone.neutral,
    this.actions = const <SolidDialogAction>[],
    this.maxWidth,
  });

  /// Heading shown at the top of the card. When both [icon] and [title] are
  /// omitted, no header is rendered.
  final String? title;

  /// Supporting paragraph rendered below the header in the message style.
  final String? message;

  /// Custom body, such as a text field or a form. It is placed in a scroll
  /// view and should normally be a `Column` with `mainAxisSize: MainAxisSize.min`.
  final Widget? content;

  /// Optional status icon shown in a tinted circle before [title].
  final IconData? icon;

  /// Semantic color of [icon]. Ignored when [icon] is `null`.
  final SolidDialogTone tone;

  /// Actions rendered at the bottom of the card. An empty list hides the
  /// action area.
  final List<SolidDialogAction> actions;

  /// Overrides [SolidDialogThemeData.maxWidth] for this dialog.
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolved = ResolvedSolidDialogTheme.of(context);
    final media = MediaQuery.of(context);
    final animationsDisabled = media.disableAnimations;
    final toneColor = switch (tone) {
      SolidDialogTone.neutral || SolidDialogTone.info => resolved.infoColor,
      SolidDialogTone.warning => resolved.warningColor,
      SolidDialogTone.danger => resolved.dangerColor,
    };
    // Text fields in the host app may be filled with the same color as the
    // dialog card, in which case an unfocused field would be invisible. Give
    // fields inside the dialog their own fill and a visible enabled border.
    final dialogFieldTheme = theme.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: resolved.inputFillColor,
      enabledBorder: OutlineInputBorder(
        borderRadius: resolved.inputBorderRadius,
        borderSide: BorderSide(color: resolved.inputBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: resolved.inputBorderRadius,
        borderSide: BorderSide(color: resolved.infoColor, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: resolved.inputBorderRadius,
        borderSide: BorderSide(color: resolved.dangerColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: resolved.inputBorderRadius,
        borderSide: BorderSide(color: resolved.dangerColor, width: 1.4),
      ),
    );
    return SafeArea(
      child: AnimatedPadding(
        duration: animationsDisabled
            ? Duration.zero
            : const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth ?? resolved.maxWidth,
                maxHeight: media.size.height * resolved.maxHeightFactor,
              ),
              // Use Material rather than a colored Container so ink ripples of
              // ListTile / InkWell descendants paint on the card surface.
              child: SizedBox(
                width: double.infinity,
                child: Material(
                  color: resolved.surfaceColor,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: resolved.panelBorderRadius,
                    side: BorderSide(color: resolved.borderColor),
                  ),
                  child: Theme(
                    key: const ValueKey<String>('solid_dialog_theme'),
                    data: theme.copyWith(
                      inputDecorationTheme: dialogFieldTheme,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Flexible(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  if (icon != null ||
                                      title != null) ...<Widget>[
                                    Row(
                                      children: <Widget>[
                                        if (icon != null) ...<Widget>[
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              color: toneColor.withValues(
                                                alpha: resolved.isDark
                                                    ? 0.2
                                                    : 0.1,
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              icon,
                                              size: 21,
                                              color: toneColor,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                        ],
                                        if (title != null)
                                          Expanded(
                                            child: Text(
                                              title!,
                                              style: resolved.titleStyle,
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (message != null || content != null)
                                      const SizedBox(height: 12),
                                  ],
                                  if (message != null)
                                    Text(
                                      message!,
                                      style: resolved.messageStyle,
                                    ),
                                  if (content != null) ...<Widget>[
                                    if (message != null)
                                      const SizedBox(height: 14),
                                    content!,
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (actions.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 18),
                            _SolidDialogActions(actions: actions),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SolidDialogActions extends StatelessWidget {
  const _SolidDialogActions({required this.actions});

  final List<SolidDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[
      for (final action in actions) _SolidDialogButton(action: action),
    ];
    if (buttons.length == 1) {
      return SizedBox(width: double.infinity, child: buttons.single);
    }
    // Large text needs the full width for each label. Below this threshold the
    // familiar equal-width side-by-side layout is kept.
    final scaledLabelSize = MediaQuery.textScalerOf(context).scale(15);
    if (buttons.length == 2 && scaledLabelSize <= 20) {
      return Row(
        children: <Widget>[
          Expanded(child: buttons[0]),
          const SizedBox(width: 10),
          Expanded(child: buttons[1]),
        ],
      );
    }
    return Column(
      children: <Widget>[
        for (var i = 0; i < buttons.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: buttons[i]),
        ],
      ],
    );
  }
}

class _SolidDialogButton extends StatelessWidget {
  const _SolidDialogButton({required this.action});

  final SolidDialogAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolved = ResolvedSolidDialogTheme.of(context);
    final onPressed = action.onPressed;
    final enabled = onPressed != null;
    final shape = RoundedRectangleBorder(
      borderRadius: resolved.actionBorderRadius,
    );
    const minimumSize = Size.fromHeight(46);
    final textStyle = resolved.actionTextStyle;
    switch (action.kind) {
      case SolidDialogActionKind.secondary:
      case SolidDialogActionKind.destructiveText:
        return TextButton(
          onPressed: enabled ? () => onPressed(context) : null,
          style: TextButton.styleFrom(
            minimumSize: minimumSize,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            foregroundColor:
                action.kind == SolidDialogActionKind.destructiveText
                ? resolved.dangerColor
                : theme.colorScheme.onSurface.withValues(alpha: 0.78),
            shape: shape,
            textStyle: textStyle,
          ),
          child: Text(action.label),
        );
      case SolidDialogActionKind.primary:
        return FilledButton(
          onPressed: enabled ? () => onPressed(context) : null,
          style: FilledButton.styleFrom(
            minimumSize: minimumSize,
            shape: shape,
            textStyle: textStyle,
          ),
          child: Text(action.label),
        );
      case SolidDialogActionKind.destructive:
        return FilledButton(
          onPressed: enabled ? () => onPressed(context) : null,
          style: FilledButton.styleFrom(
            minimumSize: minimumSize,
            backgroundColor: resolved.dangerColor,
            shape: shape,
            textStyle: textStyle,
          ),
          child: Text(action.label),
        );
    }
  }
}
