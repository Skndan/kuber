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

## Architecture

Each feature lives in `lib/features/<feature>/` and is split into three layers:

- `domain/` holds repository interfaces, use cases and value types. It never imports Flutter or the other layers.
  The plain classes in `lib/product/db/schema` are the domain models. `lib/product/db/mappers.dart` converts them to and from Drift rows.
- `data/` implements the repositories. Only this layer runs Drift queries.
- `presentation/` holds views, widgets and ViewModels. Async actions are `Command`s.
  Views handle navigation, dialogs, toasts and form keys.

Add a use case when an action coordinates several repositories or holds a business rule.
For a plain read or a single save, call the repository from the ViewModel.
Use cases that must write atomically take `AppDatabase.transaction` as a `RunInTransaction`.

Register services, repositories and use cases in `lib/app/di/app_providers.dart`.

To add a route:

1. Add a path constant to `lib/app/router/routes.dart`. Add it to `Routes.public` if it works without a session.
2. In `lib/app/router/app_router.dart`, add a factory that builds the ViewModel with `context.read()`.
3. Add a `viewModelRoute<M>` with that factory, or a `pageRoute` for a page without a ViewModel.
   The route creates the ViewModel and disposes it when the page closes.
4. Read the ViewModel in the page by extending `BaseState<W, M>`, and navigate with `context.push` or `context.go`.

After changing `lib/product/db/tables.dart`, run `dart run build_runner build` and commit the generated file. Once a build has shipped, also raise `schemaVersion` and add a migration.

`test/architecture/layering_test.dart` checks these boundaries.

## Environment values

Copy `env/example.json` to `env/dev.json` and `env/prod.json` if you need dart-define values. Those two files are git-ignored.
The VS Code launch configs already pass the matching file. Startup no longer requires Supabase keys.
Set `REVENUECAT_API_KEY` to the Test Store public key in `env/dev.json` and the Play public `goog_` key in `env/prod.json`.
Set `MIXPANEL_TOKEN` to the Mixpanel project token. Leave it empty to skip Mixpanel.

### Prod Build
Store builds must go through Shorebird so later Dart patches can reach installed copies.
Sign with the upload key (`android/key.properties` or the `KEYSTORE_*` environment variables).

```sh
shorebird release android --flavor prod --target lib/main_prod.dart --dart-define-from-file=env/prod.json -- --obfuscate --split-debug-info=build/symbols
```

The AAB is `build/app/outputs/bundle/prodRelease/app-prod-release.aab`.
`shorebird.yaml` registers only the `prod` flavor and pins Flutter `3.44.9`.
Local `dev` builds stay on plain Flutter. Do not run `shorebird init` again, or it will recreate a Shorebird app for `dev`.

A Dart-only patch for an installed version:

```sh
shorebird patch android --flavor prod --target lib/main_prod.dart --dart-define-from-file=env/prod.json --release-version <installed> --track=stable -- --obfuscate --split-debug-info=build/symbols
```

Use the same flavor, target, and obfuscation flags as the release. Shorebird applies the patch on the next cold start.

### Dev Build
```sh
flutter build apk -t lib/main_dev.dart --flavor dev --dart-define-from-file=env/dev.json --debug
```

## Release signing

Copy `android/key.properties.example` to `android/key.properties` and fill in your keystore details.
Keep the keystore outside the repo. `android/key.properties` is git-ignored and must never be committed.

You can use environment variables instead. They take precedence over the file:

| Environment variable | `key.properties` key |
| --- | --- |
| `KEYSTORE_FILE` | `storeFile` |
| `KEYSTORE_PASSWORD` | `storePassword` |
| `KEY_ALIAS` | `keyAlias` |
| `KEY_PASSWORD` | `keyPassword` |

A release build fails when any of these is missing. For a test build without a keystore, add
`-P allowDebugSigning=true` to sign with the Android debug key. Google Play rejects builds signed that way.
The flag has no effect when signing details are present.

## CI

`.github/workflows/ci.yml` runs on pushes to `dev` and `main` and on pull requests:

- `analyze-test` runs `flutter analyze`, `flutter test --coverage`, the money and budget coverage gate, and the release script tests. Analyzer errors, test failures, and coverage below 90% fail the job.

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
