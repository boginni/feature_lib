## Unreleased

- **Added:** `profile` and `passwordChange` on both paths. With `firebase_auth`: `updateDisplayName`, and `reauthenticateWithCredential` then `updatePassword`. On REST: `accounts:update`, signing in again with the current password first; the new tokens replace the session's, since Firebase ends the other sessions.
- **Added:** `initializeFirebaseApp(name: ...)` starts a named Firebase app, with its own signed-in user, for several accounts on one device; asking again for a started name gives that app back.
- **Renamed:** the package is now `feature_auth_firebase` (was `firebase_auth_adapter`), so every auth implementation sits next to `feature_auth`. Change the dependency's name and path, and the import: `package:feature_auth_firebase/feature_auth_firebase.dart`.
- **Added:** the official `firebase_auth` wherever it runs (Android, iOS, macOS, web, Windows). Pass `firebaseApp`, from the new `initializeFirebaseApp(() => DefaultFirebaseOptions.currentPlatform)`, to `createFirebaseAuthAdapter`. Without it, and on Linux, it stays on REST, so apps that don't pass it see no change.
- **Added:** `createFirebaseAuthAdapter(providersSignedInByFirebase: [...])` for `firebase_auth`'s own provider sign-in (popup on the web, system sign-in on Android and iOS), `signsInWithPhoneCodes`, and `platform` for tests (`FirebaseSdkPlatformFormat`).
- New dependencies: `firebase_auth` and `firebase_core`.
- `FirebaseAuthAdapter.create(...)` → `createFirebaseAuthAdapter(...)`, whose parameters are now `credentialDatasources`, `oneTimeCodeDatasource` and `phoneVerificationTokenDatasource`.
- **Renamed:** `ProviderCredentialSource` → `ProviderCredentialDatasource`, `GoogleDesktopCredentialSource` → `GoogleDesktopCredentialDatasource`, `OneTimeCodeServer` → `OneTimeCodeDatasource`, `PhoneVerificationTokenSource` → `PhoneVerificationTokenDatasource`.
- **Added:** `adapter.accountDeletion`, on both `firebase_auth` and REST. Firebase refuses it a while after sign-in (`recentSignInRequired`): the user signs in again and retries.

## 0.1.0

- `FirebaseAuthAdapter`: every `feature_auth` contract over Firebase's REST API.
- `GoogleDesktopCredentialSource`: Google sign-in through the browser on desktop.
