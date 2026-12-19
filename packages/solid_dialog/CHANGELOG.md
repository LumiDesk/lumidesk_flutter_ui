# Changelog

## [Unreleased]

## [0.1.1] - 2026-12-19

### Added

- Add four Android screenshots to the README and the pub.dev gallery:
  destructive confirmation, a custom three-action dialog, text input, and a
  dark-theme progress dialog.

### Changed

- Change the license from MIT to BSD-3-Clause, aligned with the other
  LumiDesk UI packages.

## [0.1.0] - 2026-12-19

### Added

- Add `SolidDialog`, an opaque self-drawn dialog card with optional tone-aware
  status icons, scrollable header/message/content, keyboard avoidance, and
  responsive action layout.
- Add `SolidDialogAction` and `SolidDialogActionKind` for secondary, primary,
  destructive, and destructive-text actions.
- Add `SolidDialogThemeData` as a `ThemeExtension` with Material 3 fallbacks
  for colors, typography, radii, sizing, barrier color, and motion durations.
- Add `showSolidDialog` for custom content and typed results.
- Add `showSolidConfirmDialog`, `showSolidInfoDialog`, and
  `showSolidTextInputDialog` helpers with `MaterialLocalizations` defaults.
- Add `runWithSolidLoadingDialog`, `runWithSolidProgressDialog`, and
  `SolidDialogProgress` for blocking tasks that close by route identity.
- Respect reduced-motion settings and switch two actions to a vertical stack at
  large text scales.
