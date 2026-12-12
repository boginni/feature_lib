# custom_auth_adapter

Your own server behind the `feature_auth` contracts. Implement one small interface per thing the server does; the pages hide the rest.

```dart
class MyServer implements AuthTokensSource, CustomEmailPasswordBackend {
  // Call the server, return AuthTokensEntity, throw AuthFailure.
}

final auth = CustomAuthAdapter.create(
  PreferencesAuthSessionStorage(SharedPreferencesAsync()),
  myServer,
  emailPassword: myServer,
);
```

| Interface | Adds |
| --- | --- |
| `AuthTokensSource` (required) | Refreshing tokens, reloading the user, signing out |
| `CustomEmailPasswordBackend` | Email and password |
| `CustomGuestBackend` | Guests and their upgrade |
| `CustomPasswordRecoveryBackend` | Recovering the password |
| `CustomEmailVerificationBackend` | Verifying the email |
| `CustomOneTimeCodeBackend` | Codes by email or phone |
| `CustomProviderBackend` | Google and others |

Backends throw `AuthFailure` with a reason the pages can explain. `sessionExpired` and `userDisabled` sign the user out. The adapter stores the session, refreshes it and turns exceptions into `Result`.

For demos and tests without a server, use `sandbox_auth_adapter`, which is also a full example of these backends.
