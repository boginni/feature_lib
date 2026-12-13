# firebase_auth_adapter

Firebase Auth behind the `feature_auth` contracts. It calls Firebase's REST API instead of FlutterFire, which has no Linux support.

```dart
final auth = createFirebaseAuthAdapter(
  Dio(),
  PreferencesAuthSessionDatasource(SharedPreferencesAsync()),
  settings: const FirebaseAuthSettingsEntity(apiKey: Environment.firebaseApiKey),
  languageCode: () => 'pt',
);
```

Pass a plain `Dio()`, without your server's interceptors. `languageCode` is the language of the emails. Enable each method in the Firebase console, under Authentication.

The Firebase user isn't shared with FlutterFire plugins. For Firestore and others, send `auth.session.accessToken()` in their REST calls.

## Links in emails

Firebase's own pages handle them by default, with no setup. To use this library's pages on the web, set the action URL in the console (Templates) to `https://<your app>/auth-action`.

## Providers

Each provider needs a `ProviderCredentialDatasource`, which gets the token that Firebase checks. Buttons appear only for the ones you pass.

- **Google on Linux, Windows and macOS:** `GoogleDesktopCredentialDatasource`, with an OAuth client of type "Desktop app" from the same Google Cloud project. `openBrowser` usually calls `launchUrl`. macOS sandboxed apps need the network client and server entitlements.
- **Google on Android, iOS and web, and the other providers:** not included yet. Implement `ProviderCredentialDatasource`, for example over `google_sign_in`.

## One-time codes

Firebase only sends codes by SMS, so there are two ways:

- **Phone:** pass a `PhoneVerificationTokenDatasource`. Outside the emulator Firebase requires a reCAPTCHA token, which the app has to get.
- **Email, or anything else:** pass a `OneTimeCodeDatasource`. Your server (a Cloud Function, for example) sends and checks the code, then answers with a Firebase custom token.

## Tests

```bash
flutter test
firebase emulators:exec --only auth --project demo-feature-auth "flutter test --run-skipped -t emulator"
```
