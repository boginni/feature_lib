## Unreleased

- Exported `AuthSubmissionController` and `AuthFailureBannerComponent`, for packages that add to this one (`feature_auth_settings`).
- **Renamed**, after what `architecture_lints` expects of each role:
  - the contracts an adapter implements: `AuthSession` → `AuthSessionRepository`, and `EmailPasswordAuth`, `GuestAuth`, `PasswordRecoveryAuth`, `EmailVerificationAuth`, `OneTimeCodeAuth` and `ProviderAuth` → the same name with `Repository` after it
  - `AuthSessionStorage` → `AuthSessionDatasource` (and `InMemoryAuthSessionStorage`, `PreferencesAuthSessionStorage`), `AuthTokensSource` → `AuthTokensDatasource`
  - `StoredAuthSession` → `AuthSessionStore`
  - `AuthDestinationResolver` → `AuthDestinationSettings`, and the `destinationResolver` parameters → `destinationSettings`
  - `AuthFieldsValidator` → `AuthFieldsFormat`, and the `validator` parameters → `fieldsFormat`
- Store states: `EmailVerificationStoreWaitingState` is `EmailVerificationStoreSuccessState` with `isVerified: false`, `SignedOut` is `Empty`; `OneTimeCodeStoreCodeRequestedState` → `OneTimeCodeStoreSuccessState`; `PasswordResetStoreInvalidParamsState` → `PasswordResetStoreFailureState`.
- **Added:** `AuthAdapter.accountDeletion` (`AccountDeletionAuthRepository`), and `AuthSessionStore.forgetTokens()` for backends that end the session after deleting the account.
- **Added:** the terms of service and privacy policy: `AuthViewSettings.legalOf` (`AuthLegalEntity`, `AuthLegalDocumentEntity`), shown under the sign-in and sign-up forms, and `AuthLegalDocumentView` to read one, as a placeholder, markdown (an asset or loaded), a web page or an external link. `AuthViewSettings` also takes `urlOpener` and `webPageBuilder`.
- New dependencies: `flutter_markdown_plus`, and `feature_url_opener` from `feature_support_lib`.

## 0.1.0

- Pages, stores and controllers for sign-in, sign-up, password recovery and reset, email verification and one-time codes.
- `AuthAdapter` and its contracts, `StoredAuthSession`, and session storages.
