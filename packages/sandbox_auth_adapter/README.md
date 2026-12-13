# sandbox_auth_adapter

A whole auth server inside the app, with no network: accounts, guests, providers, emailed links and one-time codes. For trying and testing the `feature_auth` pages.

**Never use it in production:** anyone can sign in, and passwords are stored as plain text.

```dart
final inbox = SandboxInboxController(store: SandboxInboxStore());

final auth = createSandboxAuthAdapter(
  PreferencesAuthSessionDatasource(preferences, storageKey: 'sandbox_auth_session'),
  SandboxAuthDatasource(
    SandboxAccountsDatasource(
      PreferencesAuthSessionDatasource(preferences, storageKey: 'sandbox_auth_accounts'),
    ),
    store: SandboxAuthStore(),
    onMessageSent: inbox.receive,
    responseDelay: const Duration(milliseconds: 500),
  ),
);
```

Use `InMemoryAuthSessionDatasource()` in both places to start clean every time. Give the sandbox its own storage keys, as above, so it never mixes with a real session.

## Inbox

Nothing is really sent: each email or code goes to `onMessageSent`. `SandboxInboxOverlayView`, placed in `MaterialApp.builder`, shows them in a corner of the screen. Tapping a link calls `onOpenLink`, where the app opens its page with the message's `code`. This repo's app does it in `ui/auth/sandbox/`.

## What it does

| | |
| --- | --- |
| One-time code | Always `123456` (`oneTimeCode`), by email or phone (`channel`) |
| Links | A new code per email, good for one use, lost when the app restarts |
| Providers | Sign in as `google@example.com`, `apple@example.com`… |
| Starting accounts | `SandboxAccountsDatasource(storage, initialAccounts: [...])`, used while the storage is empty |
| Failures | `backend.failNextRequest(AuthFailureReasonEnum.serverUnavailable)` |
| Expired tokens | `sessionLifetime: Duration.zero` refreshes on every use |

## In tests

```dart
final messages = <SandboxMessageEntity>[];
final backend = SandboxAuthDatasource(
  SandboxAccountsDatasource(InMemoryAuthSessionDatasource()),
  store: SandboxAuthStore(),
  onMessageSent: messages.add,
);
final auth = createSandboxAuthAdapter(InMemoryAuthSessionDatasource(), backend);
```
