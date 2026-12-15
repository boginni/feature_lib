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
| `accountDeletion` | `AccountDeletionAuthRepository`: deletes the account and ends the session |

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

## Terms of service and privacy policy

Give `AuthViewSettings` a `legalOf`. The sign-in and sign-up pages show its notice with a button per document, and `feature_auth_settings` shows the same documents as rows. Each document is shown in one of four ways:

| Content | Shows |
| --- | --- |
| `AuthLegalContentEntity.placeholder()` | "Not available yet", until the text exists |
| `.markdownAsset('packages/app_assets/assets/legal/terms_of_service_en.md')` | The markdown file, drawn with Flutter widgets. Its links open in the browser |
| `.markdown(() => repository.loadTerms())` | Markdown from anywhere else, such as your server |
| `.webPage(uri)` | The page inside the app, with `webPageBuilder: createWebViewPageBuilder()` from `feature_auth_webview`; in the browser where there is no web view (Linux, Windows, the web) |
| `.externalUrl(uri)` | The browser, straight from the button |

```dart
AuthLegalEntity getAppAuthLegal(BuildContext context) {
  return AuthLegalEntity(
    agreementNotice: context.l10n.by_continuing_you_agree_to,
    documents: [
      AuthLegalDocumentEntity(
        id: 'terms-of-service',
        title: context.l10n.terms_of_service,
        content: AuthLegalContentEntity.markdownAsset(AppAssetsLegal.termsOfServiceEnMd),
      ),
    ],
    onOpenDocumentPage: (documentId) => context.pushRoute(LegalDocumentRoute(documentId: documentId)),
    thisDocumentIsNotAvailableYet: context.l10n.this_document_is_not_available_yet,
    itOpenedInYourBrowser: context.l10n.it_opened_in_your_browser,
    openAgain: context.l10n.open_again,
  );
}
```

The app's route (`/legal?document=terms-of-service`) builds an `AuthLegalDocumentView` with an `AuthLegalDocumentController(urlOpener, AssetAuthLegalDocumentRepository(), store: ..., documentId: ...)`, so each document also opens from a URL. Copy `lib/src/ui/auth/app_auth_legal.dart` and `routes/legal_document_route.dart` from this repo's app, and the files in `app_assets/assets/legal/`.

It is a notice, not a checkbox: nothing stops sign-up until it is ticked.

## Good to know

- `currentUser()` reads the stored user, so it works offline. `accessToken()` refreshes when needed. `reloadUser()` asks the server.
- `PreferencesAuthSessionDatasource` keeps the tokens in plain preferences. Implement `AuthSessionDatasource` over a secure storage if the app needs more.
- Expected failures (wrong password, no connection) are shown on the page. Unexpected ones (`isFatal`) are also thrown to the app's global error handler.
