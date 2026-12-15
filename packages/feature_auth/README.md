# feature_auth

Login for any app: sign-in, sign-up, guest (and its upgrade), password recovery and reset, email verification and one-time codes. It holds the pages, their logic and the session, and knows no backend.

| Page | Opens for |
| --- | --- |
| `SignInView` | Email and password, providers, code, guest |
| `SignUpView` | A new account, or a guest keeping their data (`isUpgradingGuest`) |
| `PasswordRecoveryView` | Asking for the reset link |
| `PasswordResetView` | Choosing the new password, from the link's code |
| `EmailVerificationView` | Waiting for the link, or confirming its code |
| `OneTimeCodeView` | A code by email or phone |

## How it comes apart

An `AuthAdapter` is a bundle of small contracts. Only `session` is required, and the sign-in page shows only what the bundle has:

| Piece | Contract |
| --- | --- |
| `session` | `AuthSessionRepository`: the user, the access token for your server, sign out |
| `emailPassword` | `EmailPasswordAuthRepository` |
| `guest` | `GuestAuthRepository` |
| `passwordRecovery` | `PasswordRecoveryAuthRepository` |
| `emailVerification` | `EmailVerificationAuthRepository` |
| `oneTimeCode` | `OneTimeCodeAuthRepository` |
| `provider` | `ProviderAuthRepository` |

`feature_auth_firebase`, `feature_auth_custom` (your own server) and `feature_auth_sandbox` (offline, for testing) build the bundle. To change one piece, swap it:

```dart
final auth = firebaseAuth.copyWith(passwordRecovery: MyPasswordRecovery());
```

A swapped piece that signs someone in must save into the same session; see `OneTimeCodeDatasource` in `feature_auth_firebase` for codes from your own server.

## Using it in a project

```yaml
dependencies:
  feature_auth:
    path: ../feature_lib/packages/feature_auth
  feature_auth_firebase:
    path: ../feature_lib/packages/feature_auth_firebase
```

1. Register one `AuthAdapter` as a **singleton**: the session's stream and token refresh live in it.
2. Copy `lib/src/ui/auth/` from this repo's app (texts, navigator, settings, routes) and its keys from `app_l10n`.
3. Register the routes, and send signed-out users to `/sign-in` with `auth.session.currentUser()` or `watchUser()`.

`AuthDestinationSettings(requiresVerifiedEmail: true)` sends unverified users to the verification page after signing in. It decides navigation only: real protection belongs in your server or Firestore rules.

`AuthViewSettings` also takes a `headerBuilder` (your logo) and a `providerIconBuilder`. Everything else follows the app's `ThemeData`.

## Good to know

- `currentUser()` reads the stored user, so it works offline. `accessToken()` refreshes when needed. `reloadUser()` asks the server.
- `PreferencesAuthSessionDatasource` keeps the tokens in plain preferences. Implement `AuthSessionDatasource` over a secure storage if the app needs more.
- Expected failures (wrong password, no connection) are shown on the page. Unexpected ones (`isFatal`) are also thrown to the app's global error handler.
