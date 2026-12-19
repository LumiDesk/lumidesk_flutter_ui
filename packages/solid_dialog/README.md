# Solid Dialog

Polished, accessible dialogs for Flutter with solid card surfaces, tone-aware
actions, keyboard-safe layouts, and route-safe loading helpers.

Part of the [LumiDesk UI](https://github.com/LumiDesk/lumidesk_flutter_ui)
component family.

## Screenshots

| Destructive confirmation | Custom actions |
| :---: | :---: |
| ![Destructive confirmation dialog in the light theme](doc/screenshots/dialog-destructive-light.png) | ![Custom three-action dialog in the light theme](doc/screenshots/dialog-custom-light.png) |

| Text input | Progress (dark theme) |
| :---: | :---: |
| ![Single-line text input dialog in the light theme](doc/screenshots/dialog-input-light.png) | ![Progress dialog at 50 percent in the dark theme](doc/screenshots/dialog-progress-dark.png) |

## Features

- A self-drawn opaque dialog card, optionally with a tinted status icon for
  `neutral`, `info`, `warning`, and `danger` tones.
- Four action kinds: `secondary`, `primary`, `destructive`, and
  `destructiveText`.
- Typed results: dialogs return whatever the action passes to `Navigator.pop`.
- The title, message, and custom content scroll together when they are taller
  than the card; the action area stays pinned at the bottom.
- Keyboard avoidance: the card lifts above the on-screen keyboard.
- One action spans the card; two actions sit side by side with equal widths at
  normal text sizes; three or more actions, or a large text scale, use a
  full-width vertical stack.
- Built-in helpers for confirmation, information, single-line text input,
  blocking loading, and determinate or indeterminate progress.
- Blocking dialogs close by route identity, so pages pushed while a task runs
  are never popped by mistake.
- A `ThemeExtension` for matching your app's design tokens; unspecified values
  fall back to the ambient Material 3 `ColorScheme` and text theme.
- Respects `MediaQuery.disableAnimations` for users who reduce motion.
- No third-party runtime dependencies beyond Flutter itself.

## Example

The runnable gallery in [`example/`](example) opens every helper from a simple
page and shows the last result. It has Android and web platform projects:

```bash
cd packages/solid_dialog/example
flutter run
```

Pick an Android device or emulator, or a Chrome/Edge device for the web build.
The gallery uses only the package's default Material 3 theming, so it is also
a good starting point for trying your own `SolidDialogThemeData`.

## Getting started

```yaml
dependencies:
  solid_dialog: ^0.1.0
```

```dart
import 'package:solid_dialog/solid_dialog.dart';
```

### Confirmation and information

```dart
final delete = await showSolidConfirmDialog(
  context: context,
  title: 'Delete this item?',
  message: 'This action cannot be undone.',
  confirmLabel: 'Delete',
  cancelLabel: 'Keep',
  destructive: true,
);
if (delete) {
  // Remove the item.
}

await showSolidInfoDialog(
  context: context,
  title: 'About this feature',
  message: 'Everything runs locally on your device.',
  closeLabel: 'Got it',
);
```

`showSolidConfirmDialog` resolves to `true` only for the confirm action.
Cancelling, tapping the barrier, or pressing back resolves to `false`.

Default action labels come from `MaterialLocalizations` (`Cancel` / `OK`).
Pass localized labels whenever your wording differs.

### Single-line text input

```dart
final name = await showSolidTextInputDialog(
  context: context,
  title: 'Rename',
  label: 'Name',
  initialValue: 'Weekly groceries',
  maxLength: 40,
);
if (name != null) {
  // `name` is trimmed; empty results and cancellation return null.
}
```

Set `allowEmpty: true` to accept an empty (trimmed) result. `keyboardType`
selects the soft keyboard.

### Loading and progress

```dart
final backup = await runWithSolidLoadingDialog<String>(
  context: context,
  message: 'Preparing your backup…',
  task: () async {
    // Do the work; return any value.
    return 'backup-id';
  },
);
```

```dart
final progress = ValueNotifier<SolidDialogProgress?>(
  const SolidDialogProgress(label: 'Preparing…', fraction: 0),
);

final result = await runWithSolidProgressDialog<bool>(
  context: context,
  title: 'Backing up',
  progress: progress,
  onCancel: () => cancellationRequested = true,
  task: () async {
    // Update `progress.value` with a new label/fraction as the task advances.
    // Check `cancellationRequested` and stop early when asked.
    return true;
  },
);
progress.dispose();
```

Both helpers show a dialog that cannot be dismissed by the barrier or the back
button. It closes when `task` completes (or throws), and returns the task's
result. The cancel action of the progress dialog only invokes `onCancel`; the
task decides when to stop and the dialog stays until the task finishes. If the
task throws, the error propagates to the caller after the dialog is removed.
Closing uses the dialog's own route identity, never `Navigator.pop`.

Pass a `ValueListenable<String>` as `progressMessage` to update the loading
message live. If neither `message` nor `progressMessage` is given, the loading
dialog shows only a spinner, so the package never introduces untranslated text.

### Custom dialogs

`showSolidDialog<T>` returns `Future<T?>` and accepts any builder. Use
`SolidDialog` directly to compose a form or custom body:

```dart
final format = await showSolidDialog<String>(
  context: context,
  builder: (dialogContext) => SolidDialog(
    title: 'Export format',
    message: 'Pick a format for this export.',
    icon: Icons.description_outlined,
    tone: SolidDialogTone.info,
    actions: <SolidDialogAction>[
      SolidDialogAction(
        label: 'Cancel',
        onPressed: (context) => Navigator.of(context).pop(),
      ),
      SolidDialogAction(
        label: 'CSV',
        onPressed: (context) => Navigator.of(context).pop('CSV'),
      ),
      SolidDialogAction(
        label: 'JSON',
        kind: SolidDialogActionKind.primary,
        onPressed: (context) => Navigator.of(context).pop('JSON'),
      ),
    ],
  ),
);
```

Each `SolidDialogAction` callback receives the dialog's own `BuildContext`.
Call `Navigator.of(context).pop(result)` to close the dialog and deliver the
result. An action with `onPressed: null` is disabled.

Pass `barrierDismissible: false` to `showSolidDialog` to require an explicit
action. Dialog routes are pushed on the root navigator by default; pass
`useRootNavigator: false` to use the nearest navigator.

## Theming

Every color, radius, size, and duration is optional. Install
`SolidDialogThemeData` on your `ThemeData.extensions` to override the defaults:

```dart
ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
  extensions: <ThemeExtension<dynamic>>[
    SolidDialogThemeData(
      surfaceColor: Colors.white,
      borderColor: const Color(0x14151922),
      infoColor: const Color(0xFF346EDB),
      warningColor: const Color(0xFF8A5A00),
      dangerColor: const Color(0xFFC2334F),
      inputFillColor: const Color(0xFFF5F8FC),
      inputBorderColor: const Color(0xFFE1E8F1),
      panelBorderRadius: BorderRadius.circular(24),
      actionBorderRadius: BorderRadius.circular(12),
      inputBorderRadius: BorderRadius.circular(12),
      maxWidth: 360,
      maxHeightFactor: 0.82,
      barrierColor: Colors.black.withValues(alpha: 0.46),
      transitionDuration: const Duration(milliseconds: 170),
      reverseTransitionDuration: const Duration(milliseconds: 140),
    ),
  ],
)
```

Unspecified values resolve as follows:

| Token | Default |
| --- | --- |
| `surfaceColor` | `colorScheme.surfaceContainerHigh` |
| `borderColor` | `colorScheme.onSurface` at 8% opacity |
| `infoColor` (also `neutral`) | `colorScheme.primary` |
| `warningColor` | `colorScheme.tertiary` |
| `dangerColor` | `colorScheme.error` |
| `inputFillColor` | `colorScheme.surfaceContainerHighest` |
| `inputBorderColor` | `colorScheme.outlineVariant` |
| `barrierColor` | black at 46% opacity |
| `panelBorderRadius` | 24dp |
| `actionBorderRadius` | 12dp |
| `inputBorderRadius` | 12dp |
| `maxWidth` | 360dp |
| `maxHeightFactor` | 0.82 |
| `transitionDuration` | 170ms |
| `reverseTransitionDuration` | 140ms |
| Title style | `titleMedium` at 18sp, weight 800 |
| Message style | `bodyMedium`, height 1.5, `onSurface` at 66% |
| Action text style | `labelLarge` at 15sp, weight 700 |

Title, message, and action typography can be overridden with `titleStyle`,
`messageStyle`, and `actionTextStyle`.

Dialogs always paint an opaque surface; they never use blur, refraction, or a
translucent card. Input fields inside a dialog get their own fill and a visible
enabled border so an unfocused field stays readable even when the app's normal
form fields share the card color.

## Accessibility and motion

- Touch targets are at least 46dp high; the barrier carries a localized
  semantics label.
- Text scaling is supported: at a label size above 20sp (the default action
  label is 15sp), two actions switch from a side-by-side row to a full-width
  vertical stack. All dialog copy lives in a scrollable area, so large text on
  narrow screens does not overflow the card.
- Layouts mirror in right-to-left locales.
- When `MediaQuery.disableAnimationsOf(context)` is true, the route transition
  durations become zero and the keyboard padding animates instantly.
- The dialog's default transition is a 170ms fade with a 0.96→1 scale; the
  reverse transition takes 140ms.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
