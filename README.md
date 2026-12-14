# App Template

A Flutter starter project with a layered architecture (domain / external / ui), a
Dart pub workspace of local packages, dependency injection, routing, localization
and unit + golden tests already wired up.

It ships with a small **URL shortener** feature as a working example of every layer.
Replace or delete it once your own features are in place.

## Project structure

```
lib/
  main.dart
  src/
    domain/      # entities, params, repository contracts, EnvironmentSettings
    external/    # datasources, models, repository implementations, interceptors
    ui/          # app shell, routes, pages, controllers/stores, components
packages/
  app_assets/                # images and other assets + generated accessors
  app_design_system/         # shared widgets (atoms)
  app_l10n/                  # ARB files + generated localizations
  feature_auth/              # login pages, logic and contracts, for any backend
  feature_settings/          # saved settings, without UI
  feature_settings_components/ # rows and layouts for a settings page
  feature_auth_settings/     # the account section of a settings page
  feature_git/               # git on many repositories: status, commit, push
  feature_git_components/    # widgets, dialogs and a ready page for it
  firebase_auth_adapter/     # Firebase behind the feature_auth contracts
  custom_auth_adapter/       # your own server behind them
  sandbox_auth_adapter/      # an offline server inside the app, for testing
test/                        # unit and golden tests mirroring lib/src
icons/                       # launcher icons for Android / iOS / Web
```

`custom_go_router` (typed routes) and `error_handler_with_result` (`Result` / `Failure`)
are shared with other projects: clone `feature_support_lib` next to this folder.

## Getting started

```bash
flutter pub get
flutter run
```

Runtime configuration is read with `String.fromEnvironment` in
`lib/src/domain/environment_settings.dart` (for example `--dart-define=BASE_URL=...`).
`example.env` lists the expected keys.

### Trying the login pages

```bash
flutter run --dart-define=USES_SANDBOX_AUTH=true --dart-define=INITIAL_PATH=/sign-in
```

Everything runs offline: accounts are saved on this computer, the one-time code is
`123456`, and the "Sandbox inbox" button shows the emails that would have been sent. How to use the packages in
another project: [`packages/feature_auth`](packages/feature_auth/README.md) and
[`packages/feature_settings`](packages/feature_settings/README.md).

### Tests

```bash
flutter test                    # all tests
flutter test --update-goldens   # regenerate golden images
```

### Localization

Edit the ARB files in `packages/app_l10n/lib/src/l10n/`, then run:

```bash
cd packages/app_l10n && flutter gen-l10n
```

### Assets

Put files in `packages/app_assets/assets/<folder>/`, then regenerate the accessors:

```bash
cd packages/app_assets && dart run scripts/generate_sources.dart
```

## Starting a new project from this template

1. Clone the repo into a new folder and reset the git history if you want:
   `rm -rf .git && git init`.
2. Rename the app. Replace these placeholders with your own values:
   | Placeholder | Where |
   |---|---|
   | `app_template` (Dart package name) | `pubspec.yaml` and every `package:app_template/` import |
   | `com.example.app_template` | `android/app/build.gradle.kts` (`namespace`, `applicationId`) and the Kotlin package folder `android/app/src/main/kotlin/com/example/app_template/` |
   | `com.example.appTemplate` | `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj/project.pbxproj` |
   | `App Template` | Display name in `ios/Runner/Info.plist`, the app title in `lib/src/ui/app/app_widget.dart` and `app_title` in the ARB files |
   | `app_template` (label) | `android:label` in `android/app/src/main/AndroidManifest.xml` |
3. Replace the launcher icons in `icons/` and the platform folders.
4. Remove or replace the example URL shortener feature (`lib/src/**/shorten*`,
   `lib/src/ui/home`, `lib/src/ui/history` and their tests).
