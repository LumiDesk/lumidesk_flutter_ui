# LumiDesk UI

Reusable, dependency-light Flutter UI packages maintained by
[LumiDesk](https://github.com/LumiDesk).

This repository is a [Dart pub workspace](https://dart.dev/tools/pub/workspaces):
a monorepo of small, independently published packages. Every package is
self-contained and can be used on its own. Apps only depend on the packages
they actually use; packages that are not listed in an app's `pubspec.yaml` are
never downloaded, resolved, or bundled.

## Packages

| Package | Description | License | pub.dev |
| --- | --- | --- | --- |
| [`anchored_menu`](packages/anchored_menu) | Anchored popup menus with recursive card-style submenus, keyboard navigation, and theme support. | BSD-3-Clause | [anchored_menu](https://pub.dev/packages/anchored_menu) |
| [`solid_dialog`](packages/solid_dialog) | Opaque, themeable dialogs with tone-aware actions and route-safe loading/progress helpers. | MIT | [solid_dialog](https://pub.dev/packages/solid_dialog) |

More packages will be added under [`packages/`](packages). Each package keeps
its own README, CHANGELOG, LICENSE, tests, and example.

## Repository layout

```text
.
├── pubspec.yaml                  # Workspace root; lists no dependencies of its own
├── packages/
│   └── anchored_menu/            # One independently published package per directory
│       ├── lib/                  # Package source; public API through lib/<name>.dart
│       ├── test/                 # Widget and unit tests for this package
│       ├── example/              # Runnable example app (a workspace member too)
│       ├── doc/screenshots/      # Images used by README and pub.dev
│       └── pubspec.yaml          # Has `resolution: workspace`
├── .github/workflows/            # CI and per-package publish workflows
└── AGENTS.md                     # Maintenance rules for this repository
```

## Development

Requires Flutter 3.47.2 (Dart 3.13.2). Run commands from the repository root:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze

# Tests always run in a specific package (or its example) directory.
(cd packages/anchored_menu && flutter test)
(cd packages/anchored_menu/example && flutter test)

# Verify what would be uploaded for a package.
dart pub -C packages/anchored_menu publish --dry-run
```

The workspace shares a single `pubspec.lock` and `.dart_tool/package_config.json`
at the repository root; both are managed by `flutter pub get` and must not be
created inside individual packages. Packages can depend on each other with a
normal version constraint (for example `anchored_menu: ^0.1.4`): inside the
workspace pub resolves the local copy, while consumers get the version hosted
on pub.dev.

### Adding a package

1. Create `packages/<package_name>/` with its own `pubspec.yaml`, and add
   `resolution: workspace` to it. The root `workspace` globs pick it up
   automatically. Verify with `dart pub workspace list`.
2. Keep everything the package needs inside its directory. Only files under the
   package directory are included in the published archive, so its pubspec,
   analysis options, README, and license must not reference files outside it.
3. Give the package a neutral name that describes what it does. Do not prefix
   packages with the name of an app or use an app-specific brand.
4. Add the package's README, CHANGELOG (`## [Unreleased]` plus released
   versions), LICENSE, tests, screenshots, and example. Add a matching
   `.github/workflows/publish-<package>.yml` when the package is ready to
   publish.

## Publishing

Packages are versioned and released independently. Release tags use the
`<package>-v<version>` form, for example `anchored_menu-v0.1.4`. Each package
has its own tag pattern on pub.dev (`<package>-v{{version}}`) and its own
GitHub Actions workflow that publishes from `packages/<package>` through
GitHub OIDC. No long-lived pub.dev credentials are stored in the repository.

A brand-new package must first be published manually by a maintainer; pub.dev
only supports automated publishing for packages that already exist. Never
reuse, move, or delete a tag for a version that has been published.

## License

Code in this repository is released under the [MIT License](LICENSE). Packages
may ship their own license: [`anchored_menu`](packages/anchored_menu) remains
under BSD-3-Clause, see its [LICENSE](packages/anchored_menu/LICENSE). Check
the license in the package directory before redistributing.

## Issues

Please use the repository's [issue tracker](https://github.com/LumiDesk/lumidesk_flutter_ui/issues).
External pull requests are not accepted; accepted changes are implemented by
the maintainers.
