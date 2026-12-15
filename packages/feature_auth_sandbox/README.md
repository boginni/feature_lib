# feature_auth_sandbox

A whole auth server inside the app, with no network: accounts, guests, providers, emailed links and one-time codes. For trying and testing the `feature_auth` pages.

**Never use it in production:** anyone can sign in, and passwords are stored as plain text.

```dart
final auth = createSandboxAuthAdapter(
  PreferencesAuthSessionDatasource(preferences, storageKey: 'sandbox_auth_session'),
  SandboxAuthDatasource(
    SandboxAccountsDatasource(
      PreferencesAuthSessionDatasource(preferences, storageKey: 'sandbox_auth_accounts'),
    ),
    store: SandboxAuthStore(),
    verifiesEmailOnSignUp: true,
    responseDelay: const Duration(milliseconds: 500),
  ),
);
```

Use `InMemoryAuthSessionDatasource()` in both places to start clean every time. Give the sandbox its own storage keys, as above, so it never mixes with a real session.

## Emails and codes

Nothing is sent, and the package shows nothing on screen. Each email or code goes to `onMessageSent`, if given: tests read the codes there, and an app may show a message on its own page. With `verifiesEmailOnSignUp: true`, new accounts don't need the verification link at all.

## What it does

| | |
| --- | --- |
| One-time code | Always `123456` (`oneTimeCode`), by email or phone (`channel`) |
| Links | A new code per email, good for one use, lost when the app restarts |
| Providers | Sign in as `google@example.com`, `apple@example.com`… |
| Starting accounts | `SandboxAccountsDatasource(storage, initialAccounts: [...])`, used while the storage is empty |
| Deleting the account | Removes it from the saved accounts |
| Failures | `backend.failNextRequest(AuthFailureReasonEnum.serverUnavailable)`, or `recentSignInRequired` to try the deletion refused |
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
