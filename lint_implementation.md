# Rolling out the new architecture_lints

The 14 new rules are now turned on in `analysis_options.yaml`: `repository_takes_no_functions`, `data_store_holds_state`, `factory_without_io`, `repository_methods_return_future`, `avoid_dart_io`, `max_two_plain_checks`, `avoid_negated_if`, `avoid_nested_ternary`, `plain_collection_elements`, `avoid_map_entry_pattern`, `blank_line_around_collection_for`, `doc_comment_shape`, `avoid_if_wrapping_if` and `assets_in_assets_package`.

## Numbers

| | `dart analyze` |
| --- | --- |
| Before, with the old rule set | 89 issues (71 of them `name_what_it_is`, from its new `emptyNouns`) |
| With the new rules on, before any fix | 358 |
| After this work | 241 |

- `flutter test` at the root gives the same result before and after: the 3 known golden failures, plus `widget_test.dart` (`MyApp`).
- Every package I touched passes its own tests: `app_design_system`, all the `feature_auth*` packages, `feature_git*`, `feature_mcp`, `feature_settings*`.
- No package's public API changed. The one rename that callers can see is the positional `Settings.set(setting, newValue)`, and renaming a positional parameter doesn't break callers. So I didn't touch any CHANGELOG.

## What is now clean

All of these report zero:

- `avoid_negated_if`
- `max_two_plain_checks`
- `avoid_nested_ternary`
- `plain_collection_elements`
- `avoid_map_entry_pattern`
- `blank_line_around_collection_for`
- `avoid_if_wrapping_if`
- `repository_takes_no_functions`
- `factory_without_io`
- `assets_in_assets_package`

`name_what_it_is` has every real case fixed (see below for what is left). Things worth knowing:

- **`data_store_holds_state` in the app:** `ShortenUrlHistoryStore` now only holds the list and answers `latest(params)`. `ShortenUrlDatasource` does the inserting. The test uses a real store instead of a mock.
- **`data_store_holds_state` in `feature_settings`:** `SettingsValuesStore` lost `startWriting`, `finishWriting` and `cancelWriting`. They are now private methods of `Settings`, with the same behaviour.
- **`git_diff_format.dart`:** the else-if chain was reordered (`@@`, then hunk lines, then file headers). A new `_hunkLineKindOf` stops each branch from checking `!inHunks && line.startsWith(...)`. The result is the same, because no line can match two branches.

## Problems found in the lints

1. **`name_what_it_is` ignores setters (bug).** `checkParameter` receives `isOfSetter` but never reads it. The README and CHANGELOG say a setter's `value` is fine, yet every `set state(XStoreState value)` is reported. That is about 40 of the 44 `name_what_it_is` issues left. I left those setters alone. The fix in the lint is probably `if (isOfSetter && emptyNouns.contains(name.lexeme)) return;`.
2. **`doc_comment_shape` reports generated code.** `packages/app_assets/lib/app_assets.dart` starts with `/// GENERATED CODE - DO NOT MODIFY BY HAND`, written by `scripts/generate_sources.dart`. The lint could skip files whose header says GENERATED, as other tools do. Writing `//` instead in the generator would only trip `avoid_comments`.
3. **`x == false` breaks type promotion. Worth a line in the README.** `avoid_negated_if` suggests `x == false`. Dart promotes through `if (!isOk)`, where `final isOk = a != null && ...`, but not through `isOk == false`. This caused two compile errors (`sandbox_auth_datasource.dart`, `account_settings_view.dart`). The fix was to name the opposite (`isPasswordWrong = account == null || ...`), which promotes again.
4. **`avoid_negated_if` with `!mounted || !wasSent`.** `!mounted` is allowed, but its partner is still reported. I split these into `if (!mounted) return;` followed by `if (wasSent) { … }`. That reads fine, but the README could show it as the usual pattern.
5. **`avoid_hardcoded_text` on `hint: Text('https://')`.** This is a URL scheme, not words, so it looks like a false positive. Left as is.
6. **`avoid_widget_methods` on `ThemeRegistryWidget.of`.** It returns an `InheritedWidget`, which is Flutter's `of(context)` idiom, so it looks like a false positive. Left as is.
7. **`use_caught_error` on `on PathNotFoundException { return const []; }`** (`feature_mcp`). Handling one exact type with no variable is a deliberate choice ("no file yet = no lines"). An `on Type` clause without `catch` could be exempt. Left as is.

## Left as it was, on purpose

- **`doc_comment_shape`: 147 issues, all in packages.**
  - 125 are "reads like a comment". Nearly all of them document contracts and entities of shared packages, such as what `AuthAccountsRepository.addAccount` returns when the active account has no user. Deleting them loses knowledge other projects rely on.
  - Rewriting 147 docs into the Flutter shape (12-word summary plus `[reference]` or `QUIRK:`) is a large writing job that needs the author's judgement. It deserves its own pass, package by package.
  - I fixed the one app doc (`auth_action_route.dart`).
  - The 12-word limit fails many good docs with long but clear summaries. Maybe raise it, or count only the first sentence.
- **`repository_methods_return_future`: 13 issues.**
  - The sync members are `channel`, `providers` and `isRemembering` on the `feature_auth` capability contracts and all their backends, plus `sendTouches` and `pressNavigationButton` on `EmulatorScreenRepository`.
  - Changing them breaks `feature_auth` and `feature_android_emulator` for `../vaibe_piano` and `../linux_gaming`.
  - The auth ones describe what a backend can do (fixed configuration), not data loaded from anywhere. They look like a valid exception, or they should move to an entity the adapter exposes.
  - The emulator ones are fire-and-forget writes into a gRPC stream. Making them `Future` is possible but needs that package's author.
- **`data_store_holds_state` on `AuthSessionStore`: 15 issues.**
  - It is an exported class with constructor parameters and async refresh logic, really a session repository.
  - The rule wants it split: a dumb store (tokens, pending refresh) plus a repository or datasource that does the work.
  - That changes `feature_auth`'s public API and its auth flow, so I didn't do it unasked.
- **`avoid_dart_io`: 5 issues.**
  - `feature_git` uses `Directory` and `Process`. `platform_io` covers these, but the fix needs a new edge `feature_git → platform_io` and a constructor change to `GitDatasource` that `../project_tracker` would see.
  - `feature_mcp` uses `stdin`/`stdout` and `File`. `platform_io` has no standard input/output datasource.
  - `feature_auth_firebase`'s Google desktop sign-in uses `HttpServer` as a loopback redirect. `platform_io` has nothing for that either.
  - These need `platform_io` to grow first.
- **`name_what_it_is`, not counting the setter bug:**
  - `signsInWithPhoneCodes` is a public named parameter of `createFirebaseAuthAdapter`, so renaming it breaks callers.
  - `SettingEntity.encode(T value)` is an abstract API method; renaming it would trigger `avoid_renaming_method_parameters` in every subclass elsewhere.
- **Reports that were there before the new rules, left unchanged:**
  - `class_says_what` on `AuthAdapter`, `AuthNavigator`, `McpToolController`, `SettingEntity`, `SettingsPlugin` and `RememberableAuthSessionDatasource`. These are API names.
  - `avoid_mutable_fields` and `repository_returns_result` in `feature_auth`'s remember-session code.
  - `avoid_constructor_logic` in `EmulatorProtobufModel`.
  - `avoid_one_letter_names` on `GetIt i` in `app_dependencies.dart`. CLAUDE.md itself documents the `i.get()` convention, so CLAUDE.md and the rule disagree; one of them should change.

## Smaller notes

- Many `avoid_negated_if` fixes ended up as `x == false`, because renaming would have touched API or tests (`isPasswordCorrect`, `isFormValid`). Where a local could be named for what is true, I did that instead (`isActiveAccountMissing`, `isEmailMalformed`, `shouldSkipStoredUser`).
- `json_text_settings_datasource.dart` now uses `setting.key: ?setting.value` (null-aware map elements) instead of `if (value is Object)`. It behaves the same.
- Line endings: some files in this repository are CRLF. Watch for editors or scripts that silently switch them to LF.
