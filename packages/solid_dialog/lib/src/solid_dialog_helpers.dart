import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'solid_dialog.dart';
import 'solid_dialog_route.dart';
import 'solid_dialog_theme.dart';

SolidDialogRoute<T> _createRoute<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required bool dismissible,
}) {
  final resolved = ResolvedSolidDialogTheme.of(context);
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return SolidDialogRoute<T>(
    builder: builder,
    dismissible: dismissible,
    modalBarrierColor: resolved.barrierColor,
    modalBarrierLabel: MaterialLocalizations.of(context)
        .modalBarrierDismissLabel,
    enterDuration: reduceMotion ? Duration.zero : resolved.transitionDuration,
    exitDuration: reduceMotion
        ? Duration.zero
        : resolved.reverseTransitionDuration,
  );
}

/// Opens a [SolidDialog] (or custom content inside the same route) and returns
/// the value passed to `Navigator.pop`.
///
/// [builder] receives the dialog's own context. Push the card from a page with
/// `showSolidDialog(context: context, builder: (dialogContext) => SolidDialog(...))`.
///
/// Tapping the barrier or pressing the system back button resolves the future
/// with `null` when [barrierDismissible] is `true`. Pass `false` for dialogs
/// that demand an explicit choice. The route is pushed on the root navigator by
/// default; pass [useRootNavigator] `false` to show it in the nearest navigator.
Future<T?> showSolidDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  return navigator.push<T>(
    _createRoute<T>(
      context: context,
      builder: builder,
      dismissible: barrierDismissible,
    ),
  );
}

/// Shows a confirmation dialog with a cancel action and a confirm action.
///
/// Returns `true` only when the user activates the confirm action. Tapping the
/// barrier, pressing back, or activating cancel returns `false`.
///
/// The default labels come from [MaterialLocalizations]. Pass [confirmLabel]
/// and [cancelLabel] with strings localized by the host app when its wording
/// differs. Setting [destructive] adds a warning icon and styles the confirm
/// action as a filled danger button.
Future<bool> showSolidConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final localizations = MaterialLocalizations.of(context);
  final confirmed = await showSolidDialog<bool>(
    context: context,
    builder: (dialogContext) => SolidDialog(
      title: title,
      message: message,
      icon: destructive ? Icons.warning_amber_rounded : null,
      tone: destructive ? SolidDialogTone.danger : SolidDialogTone.neutral,
      actions: <SolidDialogAction>[
        SolidDialogAction(
          label: cancelLabel ?? localizations.cancelButtonLabel,
          onPressed: (context) => Navigator.of(context).pop(false),
        ),
        SolidDialogAction(
          label: confirmLabel ?? localizations.okButtonLabel,
          kind: destructive
              ? SolidDialogActionKind.destructive
              : SolidDialogActionKind.primary,
          onPressed: (context) => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Shows a read-only information dialog with a single acknowledgement action.
///
/// Returns a future that completes when the dialog is closed. The default
/// action label comes from [MaterialLocalizations]; pass [closeLabel] to use
/// the host app's localized wording.
Future<void> showSolidInfoDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? closeLabel,
}) {
  final localizations = MaterialLocalizations.of(context);
  return showSolidDialog<void>(
    context: context,
    builder: (dialogContext) => SolidDialog(
      title: title,
      message: message,
      icon: Icons.info_outline_rounded,
      tone: SolidDialogTone.info,
      actions: <SolidDialogAction>[
        SolidDialogAction(
          label: closeLabel ?? localizations.okButtonLabel,
          kind: SolidDialogActionKind.primary,
          onPressed: (context) => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

/// Shows a single-line text input dialog.
///
/// Returns the trimmed text when the user confirms. Returns `null` when the
/// dialog is dismissed, or when the trimmed text is empty and [allowEmpty] is
/// `false`. [initialValue] is not trimmed. [maxLength] limits the number of
/// characters accepted by the field; [keyboardType] selects the soft keyboard.
///
/// Default action labels come from [MaterialLocalizations]; override them with
/// [confirmLabel] and [cancelLabel] when the host app uses different wording.
Future<String?> showSolidTextInputDialog({
  required BuildContext context,
  required String title,
  required String label,
  String initialValue = '',
  bool allowEmpty = false,
  TextInputType? keyboardType,
  int? maxLength,
  String? confirmLabel,
  String? cancelLabel,
}) async {
  final localizations = MaterialLocalizations.of(context);
  final result = await showSolidDialog<String>(
    context: context,
    builder: (dialogContext) => _SolidTextInputDialog(
      title: title,
      label: label,
      initialValue: initialValue,
      keyboardType: keyboardType,
      maxLength: maxLength,
      confirmLabel: confirmLabel ?? localizations.okButtonLabel,
      cancelLabel: cancelLabel ?? localizations.cancelButtonLabel,
    ),
  );
  final trimmed = result?.trim();
  if (trimmed == null || (!allowEmpty && trimmed.isEmpty)) {
    return null;
  }
  return trimmed;
}

class _SolidTextInputDialog extends StatefulWidget {
  const _SolidTextInputDialog({
    required this.title,
    required this.label,
    required this.initialValue,
    required this.confirmLabel,
    required this.cancelLabel,
    this.keyboardType,
    this.maxLength,
  });

  final String title;
  final String label;
  final String initialValue;
  final String confirmLabel;
  final String cancelLabel;
  final TextInputType? keyboardType;
  final int? maxLength;

  @override
  State<_SolidTextInputDialog> createState() => _SolidTextInputDialogState();
}

class _SolidTextInputDialogState extends State<_SolidTextInputDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SolidDialog(
      title: widget.title,
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.maxLength == null
            ? null
            : <TextInputFormatter>[
                LengthLimitingTextInputFormatter(widget.maxLength),
              ],
        decoration: InputDecoration(labelText: widget.label),
      ),
      actions: <SolidDialogAction>[
        SolidDialogAction(
          label: widget.cancelLabel,
          onPressed: (context) => Navigator.of(context).pop(),
        ),
        SolidDialogAction(
          label: widget.confirmLabel,
          kind: SolidDialogActionKind.primary,
          onPressed: (context) => Navigator.of(context).pop(_controller.text),
        ),
      ],
    );
  }
}

/// Shows a blocking dialog while [task] runs and returns its result.
///
/// The dialog cannot be dismissed by tapping the barrier or pressing back; it
/// closes only when [task] completes. Closing is tied to this dialog's own
/// route identity, so pages pushed while the task is running are not popped by
/// mistake. If [task] throws, the error propagates to the caller after the
/// dialog is removed.
///
/// [message] is the static status line. When [progressMessage] is provided,
/// its current value is shown instead and rebuilt as it changes. If both are
/// omitted, the dialog shows only a spinner so no untranslated text is
/// introduced by the package.
Future<T> runWithSolidLoadingDialog<T>({
  required BuildContext context,
  required Future<T> Function() task,
  String? message,
  ValueListenable<String>? progressMessage,
}) {
  return _runWithBlockingSolidDialog<T>(
    context: context,
    builder: (context) => SolidDialog(
      content: Row(
        children: <Widget>[
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.6),
          ),
          if (progressMessage != null || message != null) ...<Widget>[
            const SizedBox(width: 14),
            Expanded(
              child: progressMessage != null
                  ? ValueListenableBuilder<String>(
                      valueListenable: progressMessage,
                      builder: (context, value, _) => Text(value),
                    )
                  : Text(message!),
            ),
          ],
        ],
      ),
    ),
    task: task,
  );
}

/// Snapshot of a [runWithSolidProgressDialog] task's progress.
class SolidDialogProgress {
  const SolidDialogProgress({required this.label, this.fraction});

  /// Localized status line, for example "Packing backup…".
  final String label;

  /// Progress from 0 to 1, or `null` for an indeterminate progress bar.
  final double? fraction;
}

/// Shows a cancellable, blocking progress dialog while [task] runs and returns
/// its result.
///
/// [progress] supplies the stage label and the optional fraction. When
/// [onCancel] is provided, a cancel action is shown; tapping it only invokes
/// the callback, and the dialog stays until [task] completes. Label the action
/// with [cancelLabel], or use the [MaterialLocalizations] default.
///
/// Like [runWithSolidLoadingDialog], the dialog is removed by route identity
/// and cannot be dismissed by the barrier or back button.
Future<T> runWithSolidProgressDialog<T>({
  required BuildContext context,
  required String title,
  required ValueListenable<SolidDialogProgress?> progress,
  required Future<T> Function() task,
  VoidCallback? onCancel,
  String? cancelLabel,
}) {
  final localizations = MaterialLocalizations.of(context);
  return _runWithBlockingSolidDialog<T>(
    context: context,
    builder: (context) => SolidDialog(
      title: title,
      content: _SolidProgressBody(progress: progress),
      actions: onCancel == null
          ? const <SolidDialogAction>[]
          : <SolidDialogAction>[
              SolidDialogAction(
                label: cancelLabel ?? localizations.cancelButtonLabel,
                onPressed: (_) => onCancel(),
              ),
            ],
    ),
    task: task,
  );
}

/// Blocking dialog whose route is removed by identity, never by `Navigator.pop`.
Future<T> _runWithBlockingSolidDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required Future<T> Function() task,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = _createRoute<void>(
    context: context,
    builder: builder,
    dismissible: false,
  );
  final pushed = navigator.push<void>(route);
  try {
    return await task();
  } finally {
    if (route.isActive) {
      navigator.removeRoute(route);
    } else {
      unawaited(
        pushed.whenComplete(() {
          if (route.isActive) {
            navigator.removeRoute(route);
          }
        }),
      );
    }
  }
}

class _SolidProgressBody extends StatelessWidget {
  const _SolidProgressBody({required this.progress});

  final ValueListenable<SolidDialogProgress?> progress;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SolidDialogProgress?>(
      valueListenable: progress,
      builder: (context, value, _) {
        final fraction = value?.fraction;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              value?.label ?? '',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 6,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
              ),
            ),
            if (fraction != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                '${(fraction * 100).round()}%',
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: 0.58),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
