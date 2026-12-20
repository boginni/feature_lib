## Unreleased

- **Renamed:** the package is now `feature_auth_sandbox` (was `sandbox_auth_adapter`), so every auth implementation sits next to `feature_auth`. Change the dependency's name and path, and the import: `package:feature_auth_sandbox/feature_auth_sandbox.dart`.
- **Removed:** the inbox (`SandboxInboxOverlayView`, `SandboxInboxController`, `SandboxInboxStore`, `SandboxInboxTextsEntity`). An auth library has no business showing emails on the app's screens. `onMessageSent` stays, for tests and for an app that wants to show a message itself.
- `SandboxAuthDatasource(verifiesEmailOnSignUp: true)`: new accounts start with a verified email, for apps that show no emails.
- **Added:** changing the name and the password (`profile`, `passwordChange`); a wrong current password fails as `invalidCredentials`.

- `SandboxAuthAdapter.create(...)` → `createSandboxAuthAdapter(...)`.
- **Renamed:** `SandboxAuthBackend` → `SandboxAuthDatasource`. It now takes a `SandboxAuthStore`, which holds the codes it sent.
- **Added:** deleting the account (`adapter.accountDeletion`).

## 0.1.0

- `SandboxAuthAdapter` and `SandboxAuthBackend`: every `feature_auth` contract, offline, with saved or temporary accounts and failures on demand.
- `SandboxInboxOverlayView`: the emails and codes that would have been sent.
