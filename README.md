# kuber

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

### Prod Build
```sh
flutter build appbundle -t .\lib\main_prod.dart --flavor prod --obfuscate --split-debug-info=/symbols
```

### Dev Build
```sh
flutter build appbundle -t .\lib\main_dev.dart --flavor dev --obfuscate --split-debug-info=/symbols
```

## Versioning

Every push or merge to `main` runs `.github/workflows/release.yml`. It reads the
[Conventional Commits](https://www.conventionalcommits.org) since the last `vX.Y.Z` tag and picks the largest bump:

- `feat!:` (any type with `!`) or a `BREAKING CHANGE:` footer bumps major (`1.2.3` → `2.0.0`)
- `feat:` bumps minor (`1.2.3` → `1.3.0`)
- `fix:` or `perf:` bumps patch (`1.2.3` → `1.2.4`)
- Other types (`chore:`, `docs:`, `refactor:`, ...) don't trigger a release on their own

The workflow updates `version` in `pubspec.yaml`, increments the build number after `+`,
adds an entry to `CHANGELOG.md`, commits `chore(release): X.Y.Z`, tags it and publishes a GitHub release.

- Merge into `main` with a merge commit or rebase. A squash merge hides the individual commits.
- Merge `main` back into `dev` after a release so `dev` has the new version and changelog.
- To choose the version yourself, set a higher one in `pubspec.yaml` before merging.
  A build number raised by hand is kept as is.
- Any future build job should run after the release step in the same workflow,
  because the release commit doesn't trigger other workflows.

Preview the next release:

```sh
git fetch --tags
python3 .github/scripts/release.py
```
