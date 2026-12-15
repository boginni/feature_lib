## Unreleased

- **Added:** a row to delete the account, which asks first, when the adapter has `accountDeletion`.
- **Added:** the terms of service and privacy policy rows, from `AuthViewSettings.legalOf`, opening each document as the sign-in pages do.
- **Breaking:** `AccountSettingsTextsEntity` requires `deleteAccount`, `deleteYourAccount` and `yourAccountWillBeDeletedForGood`.

## 0.1.0

- `AccountSettingsView`, with its store, controller and texts: who is signed in, guest upgrade, email verification, password change and sign out.
