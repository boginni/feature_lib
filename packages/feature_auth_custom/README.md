# feature_auth_custom

Your own server behind the `feature_auth` contracts. Implement one small interface per thing the server does; the pages hide the rest.

```dart
class MyServer implements AuthTokensDatasource, CustomEmailPasswordDatasource {
  // Call the server, return AuthTokensEntity, throw AuthFailure.
}

final auth = createCustomAuthAdapter(
  PreferencesAuthSessionDatasource(SharedPreferencesAsync()),
  myServer,
  emailPassword: myServer,
);
```

| Interface | Adds |
| --- | --- |
| `AuthTokensDatasource` (required) | Refreshing tokens, reloading the user, signing out |
| `CustomEmailPasswordDatasource` | Email and password |
| `CustomGuestDatasource` | Guests and their upgrade |
| `CustomPasswordRecoveryDatasource` | Recovering the password |
| `CustomEmailVerificationDatasource` | Verifying the email |
| `CustomOneTimeCodeDatasource` | Codes by email or phone |
| `CustomProviderDatasource` | Google and others |
| `CustomAccountDeletionDatasource` | Deleting the account |
| `CustomProfileDatasource` | Changing the user's name |
| `CustomPasswordChangeDatasource` | Changing the password, checking the current one |

Backends throw `AuthFailure` with a reason the pages can explain. `sessionExpired` and `userDisabled` sign the user out. The adapter stores the session, refreshes it and turns exceptions into `Result`.

For demos and tests without a server, use `feature_auth_sandbox`, which is also a full example of these backends.
