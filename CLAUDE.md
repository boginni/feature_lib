# CLAUDE.md

> **This is a template.** This repository is `app_template`, a Flutter starter used to begin new projects. The rules below were distilled from a mature production app built on this template (about six months of work), so they are the target standard, not a description of every file here.
>
> **When starting a project from it, rewrite this file for that project.** Everything marked `TEMPLATE:` is a placeholder to fill in or delete: project description, platforms, configuration keys, domain vocabulary, legacy zones, domain-specific rules and protected paths. Keep the general rules (layers, packages, patterns, style) unless the project has a reason to change them. Renaming steps are in `README.md` ("Starting a new project from this template").

Rules for changing code in this repository. Architecture and setup: `README.md`.

## Project

`TEMPLATE:` Replace with what the app does, who it is for and its parts (app only, or app + server).

As shipped, the template is a **Flutter app** (repo root) with Clean Architecture (`domain` / `external` / `ui`) plus a Dart workspace in `packages/`. It contains a small **URL shortener** feature (`shorten*`, `ui/home`, `ui/history`) as a working example of every layer; replace or delete it once real features exist.

`TEMPLATE:` Domain vocabulary is **English**; list the project's domain terms here. Name new identifiers in the language of their neighbours.

## Existing code is the standard, read with context

The hand-written base (`ui/app`, `ui/shell`, `ui/settings`, `ui/home`, `ui/history`, `ui/splash`, `domain`, `external`, and `packages/`) is the reference.
- The template's example code has known gaps: the analyzer and test failures listed under Commands. Fix them when asked.
- `TEMPLATE:` List areas that were grown quickly (proofs of concept) and are due for refactoring, so their patterns are not copied (mutable controllers, large pages, doc comments everywhere, prefixed l10n keys).
- When a pattern conflicts with these rules or doesn't fit the need, point it out instead of quietly repeating or diverging from it.
- **Making later refactoring easy is the goal.** When it's unclear how something will scale, build it to come apart easily: small pieces, constructor-injected dependencies, nothing tangled with other features.
- Don't start unrequested refactors. Suggest them and let the user decide.

## Commands

```bash
flutter pub get
dart analyze                      # also runs architecture_lints; template: 1 known error (MyApp in test/widget_test.dart) and 1 known lint (home_page_golden_test)
flutter test                      # template: 3 known failures, the example goldens (shorten_url_list_tile x2, home_page)
flutter test --update-goldens
flutter run --dart-define-from-file=.env
flutter run --dart-define=USES_SANDBOX_AUTH=true --dart-define=INITIAL_PATH=/sign-in   # auth pages, no Firebase
cd packages/feature_auth_firebase && firebase emulators:exec --only auth --project demo-feature-auth "flutter test --run-skipped -t emulator"
cd packages/app_l10n && flutter gen-l10n
cd packages/app_assets && dart run scripts/generate_sources.dart
```

`TEMPLATE:` Add server/tooling commands if the project has them.

Verify with `dart analyze` (`flutter analyze` leaves out `architecture_lints`) and the tests; say when a change isn't exercised by tests.

## Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception: `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/` or `ui/`.
- `external` implements domain contracts and is the only layer touching SDKs and I/O (Dio, file system, platform channels, clipboard…). Static/singleton SDK calls go behind a class.
- Constructor parameters are interface types, never `*Impl`.

## Platform

`TEMPLATE:` State the target platforms. The template ships `android/` and `ios/` folders and web icons in `icons/`; add platforms with `flutter create --platforms=<p> .`.
- `dart:io` and platform-specific code are allowed **only inside `external/` datasources**; platform checks and `dart:io` types never leak into `domain` or `ui`.

## Workspace packages (`packages/`)

Each package is built to be **exported to another project as is**.

| Package | Holds | Depends on |
| --- | --- | --- |
| `app_l10n` | Strings (`.arb`) and `context.l10n` | — |
| `app_assets` | Images, fonts and other assets | — |
| `app_design_system` | Design-system widgets | `app_assets` |
| `feature_auth` | Sign-in, sign-up, recovery, email verification and one-time code pages, their logic, the auth contracts (`AuthAdapter`), several accounts on one device (`AuthAccountsRepository`), and the terms and privacy pages they link to (placeholder, markdown, web page or browser) | `error_handler_with_result`, `feature_url_opener` |
| `feature_settings` | Saved settings: typed values, defaults, changes as streams, delayed saving, and plugins declaring each app's own. Pure Dart, no UI and no state management | `error_handler_with_result` |
| `feature_settings_components` | Rows, groups and layouts for a settings page, taking values and callbacks | — |
| `feature_auth_settings` | The account section of a settings page: who is signed in, guest upgrade, email verification, password change, sign out, account deletion, and the terms and privacy links. Joins the two features so that neither knows the other | `feature_auth`, `feature_settings_components`, `error_handler_with_result`; `feature_auth_sandbox` in tests |
| `feature_git` | Git on many repositories at once, through the `git` command: status, diffs, fetch, commit and push. Pure Dart, no UI, so command-line tools use it too | `error_handler_with_result` |
| `feature_git_components` | The stores, controllers, widgets, dialogs and ready page (`GitRepositoriesView`) over it | `feature_git`, `error_handler_with_result` |
| `feature_mcp` | A Model Context Protocol server over standard input and output, built from an app's settings (`McpServerSettingsEntity`) and tools (`McpToolController`), with instructions, guide and hidden tools editable from the app and a diary of the calls; and the app's side (`McpConnectionRepository`): status, what agents read, sessions, commands. Pure Dart, no UI | `error_handler_with_result`, `platform_io` |
| `feature_mcp_components` | The app's MCP page (`McpConnectionPage`): build and register the program, edit what agents read, hide tools, see each session and tool call | `feature_mcp`, `error_handler_with_result` |
| `feature_agent` | Coding agents behind one `AgentAdapter` (provider, chat, terminal command, run status; live sessions and usage optional), the chat events, and each chat's saved record and history (`AgentChatHistoryRepository`, folder chosen by the app). Pure Dart, no UI | `error_handler_with_result` |
| `feature_agent_claude` | Claude Code as an `AgentAdapter` (`ClaudeAgentAdapterFactory`): `claude -p` stream-json chats, the terminal command, and `~/.claude` (sessions, transcripts, usage). Pure Dart | `feature_agent`, `error_handler_with_result` |
| `feature_android_emulator` | A running Android Emulator's screen as frames, touches with several fingers, and Back, Home and Recent apps, over the emulator's own gRPC port. Pure Dart, no UI | `error_handler_with_result`, `platform_io` |
| `feature_android_emulator_components` | The store, controller, live touchable view (`EmulatorScreenView`) and app bar buttons over it | `feature_android_emulator`, `error_handler_with_result` |
| `feature_auth_webview` | Web pages of the terms and privacy documents inside the app, on Android, iOS and macOS (`webview_flutter`) | — |
| `feature_auth_firebase` | `feature_auth` contracts over the official `firebase_auth` where it runs, and over Firebase's REST API on Linux, where it doesn't | `feature_auth`, `error_handler_with_result` |
| `feature_auth_custom` | `feature_auth` contracts over your own server | `feature_auth`, `error_handler_with_result` |
| `feature_auth_sandbox` | An offline server inside the app, for trying and testing; never in production. It shows nothing on screen: emails and codes go to `onMessageSent` | `feature_auth_custom`, `feature_auth` |

`error_handler_with_result` (`Result<T>`, the `Failure` hierarchy), `custom_go_router` (typed routes over `go_router`) and `feature_url_opener` (opening links in the browser) come from `../feature_support_lib/packages/`, by path, shared with the other projects; change them there.

**Feature packages** (`feature_<name>`, with the next ones, such as payment, following `feature_auth`) are shared with other projects by path, so they also follow these rules:
- `domain/` (entities, contracts), `data/` (storage, I/O) and `ui/` (stores, controllers, components, views). Contracts are split by capability, and each backend is its own `feature_<feature>_<backend>` package (`feature_auth_firebase`, `feature_auth_sandbox`) that the feature package never imports. Everything about one feature starts with its name, so its packages sit together in `packages/`.
- They have no l10n and no router: texts and a navigator arrive through parameters. This app's strings live in `app_l10n`, and `lib/src/ui/auth/` and `lib/src/ui/settings/` are the reference integrations.
- They may only use `Result` and `Failure` from `error_handler_with_result`: `../vaibe_roles` still has its own copy, with nothing else in it.
- After changing a package's API, name it in its `CHANGELOG.md` and run `flutter analyze` in the projects that use it. `feature_settings` and `feature_settings_components`: `../project_tracker` and `../app_template`. `feature_git` and `feature_git_components`: `../project_tracker`. `feature_android_emulator` and `feature_android_emulator_components`: `../linux_gaming`. `feature_mcp` and `feature_mcp_components`: `../ec2_manager` and `../project_tracker`. `feature_agent` and `feature_agent_claude`: `../project_tracker`; planned: the Flutter IDE. `feature_auth`: `../vaibe_piano`; planned: `../gestao_salao`, `../vaibe_roles`.

- A package never imports the app (`package:app_template/...`, renamed per project) or another package's `lib/src`. Edges only along the table; keep the graph shallow and acyclic and justify new edges.
- Each package is complete: own `pubspec.yaml` (`resolution: workspace`), `README.md`, `CHANGELOG.md`, barrel file `lib/<package>.dart`, and code generation run from inside it. The `app_*` packages have no `CHANGELOG.md` yet; add one when touching them.
- Reusable-outside-the-app things (strings, assets, generic widgets, infrastructure) belong in packages; app business logic stays in `lib/`.
- Use the packages: UI text goes in **both** `packages/app_l10n/lib/src/l10n/intl_en.arb` and `intl_pt.arb` via `context.l10n.<key>` (no hard-coded strings); assets go in `app_assets`, not the app `pubspec.yaml`; prefer design-system components and theme values over inline ones.
- **Strings (l10n):**
  - Name each key after its English text, written out literally in snake_case (`url_cannot_be_empty`, `sent_url_is_invalid`). "Could not load saved items" → `could_not_load_saved_items`, not `library_load_error`. Prefixed keys (`home_*`, `*_label`, `delete_item_title`) are legacy style; never copy them.
  - Use `x`, `y`, `z`, `w` for variables, in that order, both in the key and in the placeholder: "Page {x}" → `page_x`; "{x} of {y} items" → `x_of_y_items`.
  - For long texts, keep the key literal but shorten it: keep the words that identify the text and drop filler. Add a suffix such as `_title` or `_message` only when the same text needs two keys.
  - **Automate it:** the agent may move any hard-coded UI string in its own diff into both `.arb` files and run `flutter gen-l10n` without asking.
- Don't extract new packages unasked. Suggest it when it clearly fits.

## Required patterns

### Repository chain
```
domain/repositories/x_repository.dart       abstract interface class XRepository { Future<Result<T>> ... }
external/datasources/x_datasource.dart      class XDatasource { Future<T> ... }   // throws
external/repositories/x_repository_impl.dart  try { return Result.success(await datasource.m()); } catch (e, s) { return Result.failureFromCatch(e, s); }
```
- Entities and params live in `domain/dto/entities` and `domain/dto/params`; JSON parsing lives in `external/dto/models` (`XModel` → `XEntity`).
- **Datasources are the backend:** all I/O (HTTP, files, local storage, SDKs) happens there and nowhere else.
- **Repositories own business logic and composition** and may combine many datasources into one object.
- When a controller combines several repositories to build one thing, weigh (case by case) a single repository returning the finished object.
- New failures extend `Failure` and set `isFatal`: domain ones in `domain/`, HTTP ones in `external/architecture/` (`data_failures.dart`).

### UI feature
Layout per feature: `ui/<feature>/<feature>_route.dart`, `controllers/`, `pages/`, `components/` (reference: `ui/history`, `ui/home`).
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a **sealed** `XStoreState` and a factory constructor per state (`ShortenHistoryStore`).
- **A state is a screen, not a variant** (the Cubit pattern, without the package). Each state is one distinct thing the page shows, paired with its own component (`shorten_history_<state>_component.dart`): `initial`, `loading`, `empty`, `success`, `failure`. A route opened without a valid id is a `failure` (`InvalidRouteParamsFailure`), and what a page shows in several ways once loaded is a nested sealed class under `success`. Data lives only in the state where it exists (`success(List<X> items)`), so nothing is `late` or nullable waiting for a load: "items is null" can't happen. Never split one screen into several states that build the same component with small changes (`successSaving`, `editing`, `loadingMore`): that difference is data inside the state (`isSaving`, a mode enum) or a nested store. Two states that build the same component are one state.
- **A store with states always starts in `initial`** (`XStoreState _state = XStoreState.initial();`), the page before the controller has acted: an empty form, or a blank frame on a page that loads on open. Only the controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style observable fields with `notifyListeners`, without the package) for what exists whatever the state is: the selected tab, a filter, form controllers. A value that only exists once loaded goes in its state instead. A page with a single screen has fields only, no sealed state: don't invent `initial` / `success` just to have a pair; add the sealed state when a second screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes, repositories, datasources, widgets): they only assign fields and create the objects the class owns in field initializers (a store's `TextEditingController`). No loading, I/O, subscriptions, listeners, `init()` calls, computation or branching; that starts in an explicit method (`controller.init()`, called by the page after the first frame).
- **The store holds all state** that affects what the user sees or submits: data, form values, tabs, filters, toggles, expanded items, and any controller (`TextEditingController`, `ScrollController`, `AnimationController`, `FocusNode`, form keys…) needed to restore the widget as the user left it (`HomeStore` holds the URL field's controller and form key). The store creates and disposes those controllers; pages and components keep no variables of their own.
- **A small widget may keep a controller that only animates what the store already says.** A button's expand `AnimationController` can live in the button, as long as `isExpanded` is in the store.
- **Per-item state goes in nested stores.** A `ProductPageStore` (or its success state) holds a list of `ProductItemStore`s, each with its own `isExpanded`, and its controller too when that matters.
- When unsure, ask.
- **Controllers are `const`, stateless plain classes** (`HomeController`): only `final` injected dependencies (repositories positional, stores as `required` named, child controllers). No mutable fields, `late`, caches, flags, timers or subscriptions. They set `store.state` and nothing else UI-related.
- On failure: `store.state = XStoreState.failure(result.failure); result.failure.throwError();`. Never swallow errors; the global handler reports them.
- `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame callback, then switches exhaustively over the state (`ValueListenableBuilder` / `ListenableBuilder`): one component per state, one state per component.
- Widgets for one feature go in its `components/`; design-system ones in `packages/app_design_system`.
- Naming: `XComponent` is a page section owned by that page (`HomeHeaderComponent`); `XWidget` is a small reusable piece. Role suffixes `_dialog`, `_tile`, `_modal`, `_builder` stay.

### Routing
Every screen must open from a URL alone, like a web app.
- Inputs are primitives in path/query params. Never feed a screen objects via `extra`, constructors or globals. Detail screens take an **id** and load in their controller.
- `getRouteFromParams` rebuilds the full route from params only. Params are nullable and parsed leniently (`int.tryParse(params['id'] ?? '')`).
- **Expect missing or invalid params.** `hasValidParams` is never called by the router, so every screen that takes params must cope: the controller sets a failure state with `InvalidRouteParamsFailure`, and the page gives it its own text.
- Each feature has `XRouteConfig extends AppRouteConfig` (static `basePath`, `hasValidParams`, `getRouteFromParams`) and `XRoute extends AppRoute` (`toPath`, `toScreen`), registered in `ui/app/app_routes.dart`. The route builds the stores and controllers (`ShellRoute`, `HistoryRoute`).
- Navigate with typed routes (`context.goToRoute(XRoute(...))`, `context.pushRoute(...)`), never raw paths.

### Dependency injection
- Register datasources and repositories in `AppDependencies._registerAll` as `registerFactory<Interface>(() => Impl(i.get(), ...))`. Never controllers or stores; routes build those, and `main.dart` the app-wide ones.
- Debug/mock variants are chosen at registration by an `EnvironmentSettings` flag, never `if (mock)` inside production classes.
- **Scoped containers:** a route group can own a `GetIt.asNewInstance()` container (`ui/shell/shell_dependencies.dart`) for things shared only within it. New contexts with shared state get `<context>_dependencies.dart` next to their routes file.
- **Locator-resolved dependencies are positional, interface-typed params** in every layer: `ShortenUrlRepositoryImpl(i.get())`, `HomeController(AppDependencies.get(), AppDependencies.get(), store: store, ...)`. Everything the caller builds or chooses (stores, child controllers, `appController`, route params) is `required` named.
- **Only routes use a service locator.** Exceptions: the containers' own registration and bootstrap in `main.dart`. Deeper dependencies are passed through constructors from the route.
- **Defaults come through the constructor, not from statics.** A value a class uses that could ever vary (a timeout, a page size, a delay) is a constructor parameter with a default (`this.pageSize = 20`), not a `static const` read inside the class, so callers and tests can change it.

### Settings
- Saved settings (theme, language and the app's own) go through `feature_settings` (`../feature_lib/packages/`, see its `README.md`): typed values, defaults, saving and changes as streams. Don't write a settings store, repository or storage by hand.
- The app declares its own in one `SettingsPlugin` in `domain/settings/` (this app has none of its own yet). To add one, declare it there and list it in `settings`; read it with `settings.get(...)`, change it with `settings.set(...)`, and react to it with `settings.watch(...)`.
- There is one `Settings`, a singleton in `AppDependencies`, loaded in `main.dart` before the first frame. `AppWidget` saves what waits before the app closes.
- The account isn't a saved setting: its section is `AccountSettingsView`, from `feature_auth_settings`, with its store inside `SettingsStore`.
- The page is the app's own (`ui/settings`), built from `feature_settings_components`: rows, groups and layouts that take values and callbacks and know nothing about `feature_settings`. Use its rows before writing one; when one is missing, suggest adding it there.

### Configuration
- Compile-time only, via `EnvironmentSettings` (`lib/src/domain/environment_settings.dart`, `String/bool.fromEnvironment`) fed by `--dart-define-from-file=.env`. New keys go in `.env` and `example.env`.
- `TEMPLATE:` List the project's key settings (the template's example uses `BASE_URL`, `IS_PRODUCTION`, `FAVICON_PROXY`; auth uses `FIREBASE_API_KEY`, `AUTH_EMULATOR_HOST`, `USES_SANDBOX_AUTH`; `INITIAL_PATH` opens the app on any page).

### Tests
- Mirror `lib/` under `test/src/`. Name tests `given ... when ... then ...`.
- Widget tests inject fake repositories and stores (`mocktail`); no real backend.
- Visual checks may render scratch goldens outside the repo; don't commit new goldens unasked.

## Readability

The most important rules in this file: code is read far more often than it is written.

- **Names say what the thing is or does.** Variables, functions, classes, files, l10n keys: a reader should know the purpose from the name alone, without opening it. Never ambiguous, never abbreviated to save space; a long, exact name beats a short, vague one (`isLocationInAcceptedRange`, not `ok` or `geoFlag`). If a name needs a comment to explain it, rename it.
- **Simple logic over clever logic.** Don't compress conditions into one dense expression that needs careful reading. Give each condition a named variable, then combine the names:
  ```dart
  // ✗
  if (!(f && !(t < s || t > e)) != g) ...

  // ✓
  final isFormFilled = ...;
  final isWithinAllowedHours = ...;
  final isLocationInAcceptedRange = ...;
  final canCheckout = isFormFilled && isWithinAllowedHours && isLocationInAcceptedRange;

  if (canCheckout) {
    checkout();
    return;
  }
  ```
- **Keep files short; delegate.** When a file grows, split it: page sections into `components/`, behaviour into controllers, I/O into datasources, per-item state into nested stores. Small single-purpose classes; split rather than grow. The folder tree should explain the feature before any file is opened.

## Code style

- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas, `prefer_final_locals`, `unawaited_futures`, no `print`).
- **No comments**, except `// BUG:`, `// TODO:` and `// REFACTOR:`, and `///` before a declaration for something truly non-obvious (a quirk, a measured threshold, a workaround).
- `dart analyze` also runs `architecture_lints` (`../feature_support_lib`, its README lists every rule): new code follows them.
- Enum types end with `Enum` and live in a file named after them: `ColorModeEnum` in `color_mode_enum.dart` (values stay plain: `ColorModeEnum.dark`). Generated code is exempt.
- Prefer `const` constructors and immutable state.

## Coupling and duplication

A guide, not a rule: don't duplicate or extract by reflex. Validated code (a page, a datasource, a feature folder) should be liftable and copyable with little untangling.
- **Duplicate rather than tie together.** When two segments need the same few lines, copying is often better than a shared helper both now depend on.
- **Extract only with a real purpose:** a meaningful named operation, hidden complexity, or a true single point of change.
- **No webs of calls:** no features reaching into each other's controllers, stores or components. Dependencies flow one way, through constructors. Copy, or point out that it belongs in a shared place.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`, routing, design system, API formats) in a domain contract or a package, never via a helper borrowed from another feature.

## Domain-specific rules

`TEMPLATE:` Rules that come from the project's domain (how changes are measured or validated, reference cases that must never regress, invariants such as "nothing destructive"). Delete this section if there are none.

## Don't touch without asking

- `.env` and any secrets or signing files (`key.properties`, `*.jks`).
- Version in `pubspec.yaml`.
- `TEMPLATE:` User data folders, caches, model weights, scope documents (e.g. a `docs/vision.md` with an out-of-scope list).

## Git

- `TEMPLATE:` Branches (e.g. `main` plus a `dev` branch where work happens).
- **Commit only when the current request asks for it.**
