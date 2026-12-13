## Unreleased

- `FirebaseAuthAdapter.create(...)` → `createFirebaseAuthAdapter(...)`, whose parameters are now `credentialDatasources`, `oneTimeCodeDatasource` and `phoneVerificationTokenDatasource`.
- **Renamed:** `ProviderCredentialSource` → `ProviderCredentialDatasource`, `GoogleDesktopCredentialSource` → `GoogleDesktopCredentialDatasource`, `OneTimeCodeServer` → `OneTimeCodeDatasource`, `PhoneVerificationTokenSource` → `PhoneVerificationTokenDatasource`.

## 0.1.0

- `FirebaseAuthAdapter`: every `feature_auth` contract over Firebase's REST API.
- `GoogleDesktopCredentialSource`: Google sign-in through the browser on desktop.
