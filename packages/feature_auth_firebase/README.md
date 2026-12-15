# feature_auth_firebase

Firebase Auth behind the `feature_auth` contracts. It uses the official `firebase_auth` (FlutterFire) on Android, iOS, macOS, web and Windows, and Firebase's REST API on Linux, where `firebase_auth` doesn't run. The pages can't tell the two apart.

```dart
final firebaseApp = await initializeFirebaseApp(
  () => DefaultFirebaseOptions.currentPlatform,
  emulatorHost: Environment.authEmulatorHost,
);

final auth = createFirebaseAuthAdapter(
  Dio(),
  PreferencesAuthSessionDatasource(SharedPreferencesAsync()),
  settings: const FirebaseAuthSettingsEntity(
    apiKey: Environment.firebaseApiKey,
    emulatorHost: Environment.authEmulatorHost,
  ),
  firebaseApp: firebaseApp,
  languageCode: () => 'pt',
);
```

- `initializeFirebaseApp` starts Firebase where `firebase_auth` runs and gives `null` on Linux, without calling `DefaultFirebaseOptions.currentPlatform`, which throws there. Generate `firebase_options.dart` with `flutterfire configure`.
- With `firebaseApp`, the session is `firebase_auth`'s own: other FlutterFire plugins (Firestore, Storage…) see the signed-in user. Without it, or on Linux, the session lives in the `AuthSessionDatasource`, and those plugins don't see it: send `auth.session.accessToken()` in their REST calls.
- `settings`, `dio` and the `AuthSessionDatasource` are only used on REST. Pass a plain `Dio()`, without your server's interceptors.
- `languageCode` is the language of the emails and SMS. Enable each method in the Firebase console, under Authentication.

| | Android, iOS, web | macOS, Windows | Linux |
| --- | --- | --- | --- |
| Runs on | `firebase_auth` | `firebase_auth` | REST |
| Email and password, guest, recovery, verification | ✓ | ✓ | ✓ |
| Providers with a `ProviderCredentialDatasource` | ✓ | ✓ | ✓ |
| Providers by Firebase's own flow (`providersSignedInByFirebase`) | ✓ | — | — |
| Phone codes (`signsInWithPhoneCodes`) | ✓ | — | ✓, with `PhoneVerificationTokenDatasource` |
| Codes through your server (`OneTimeCodeDatasource`) | ✓ | ✓ | ✓ |

Tested on Android and on Linux, both against the Auth emulator. The web, iOS, macOS and Windows go through the same `firebase_auth` code, untested here. On Windows and macOS `firebase_auth` adds the Firebase C++ SDK or CocoaPods to the build.

## Links in emails

Firebase's own pages handle them by default, with no setup. To use this library's pages on the web, set the action URL in the console (Templates) to `https://<your app>/auth-action`.

## Providers

Buttons appear only for the providers you pass, in one of two ways:

- **`providersSignedInByFirebase`:** `firebase_auth` signs in by itself, in a popup on the web and with the system's sign-in on Android and iOS. Nothing else to install. Ignored elsewhere.
- **`credentialDatasources`:** a `ProviderCredentialDatasource` gets the token, and Firebase checks it. Works everywhere, REST included.
  - **Google on Linux, Windows and macOS:** `GoogleDesktopCredentialDatasource`, with an OAuth client of type "Desktop app" from the same Google Cloud project. `openBrowser` usually calls `launchUrl`. macOS sandboxed apps need the network client and server entitlements.
  - **Others:** implement `ProviderCredentialDatasource`, for example over `google_sign_in`.

A provider with a credential datasource uses it, even where Firebase's own flow exists.

## One-time codes

Firebase only sends codes by SMS, so there are two ways:

- **Phone:** pass `signsInWithPhoneCodes: true`. On Android, iOS and the web `firebase_auth` does the app check itself (Play Integrity, APNs, an invisible reCAPTCHA). On Linux, pass a `PhoneVerificationTokenDatasource`: outside the emulator Firebase requires a reCAPTCHA token, which the app has to get.
- **Email, or anything else:** pass a `OneTimeCodeDatasource`. Your server (a Cloud Function, for example) sends and checks the code, then answers with a Firebase custom token.

## Tests

```bash
flutter test
firebase emulators:exec --only auth --project demo-feature-auth "flutter test --run-skipped -t emulator"
```

The emulator tests cover REST. The `firebase_auth` side runs on a device; on an Android emulator call `initializeFirebaseApp` with `emulatorHost: '10.0.2.2:9099'`, and `FirebaseAuth.instanceFor(app: firebaseApp).setSettings(appVerificationDisabledForTesting: true)` for phone codes.
