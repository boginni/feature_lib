## Unreleased

- Exported `AuthSubmissionController` and `AuthFailureBannerComponent`, for packages that add to this one (`feature_auth_settings`).
- **Renamed**, after what `architecture_lints` expects of each role:
  - the contracts an adapter implements: `AuthSession` → `AuthSessionRepository`, and `EmailPasswordAuth`, `GuestAuth`, `PasswordRecoveryAuth`, `EmailVerificationAuth`, `OneTimeCodeAuth` and `ProviderAuth` → the same name with `Repository` after it
  - `AuthSessionStorage` → `AuthSessionDatasource` (and `InMemoryAuthSessionStorage`, `PreferencesAuthSessionStorage`), `AuthTokensSource` → `AuthTokensDatasource`
  - `StoredAuthSession` → `AuthSessionStore`
  - `AuthDestinationResolver` → `AuthDestinationSettings`, and the `destinationResolver` parameters → `destinationSettings`
  - `AuthFieldsValidator` → `AuthFieldsFormat`, and the `validator` parameters → `fieldsFormat`
- Store states: `EmailVerificationStoreWaitingState` is `EmailVerificationStoreSuccessState` with `isVerified: false`, `SignedOut` is `Empty`; `OneTimeCodeStoreCodeRequestedState` → `OneTimeCodeStoreSuccessState`; `PasswordResetStoreInvalidParamsState` → `PasswordResetStoreFailureState`.

## 0.1.0

- Pages, stores and controllers for sign-in, sign-up, password recovery and reset, email verification and one-time codes.
- `AuthAdapter` and its contracts, `StoredAuthSession`, and session storages.
