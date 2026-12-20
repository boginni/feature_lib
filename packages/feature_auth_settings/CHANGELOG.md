## Unreleased

- **Added:** a row to change the name, when the adapter has `profile` (`AccountDisplayNameTile`, `ChangeDisplayNameDialog`), and one to change the password in the app, with the current one, when it has `passwordChange` (`AccountPasswordChangeTile`, `ChangePasswordDialog`). That row takes the place of the reset-link row. Both dialogs show their own failures, through `AccountSettingsStore.dialogSubmission`.
- **Breaking:** `AccountSettingsTextsEntity` requires `name`, `changeName`, `nameCannotBeEmpty`, `currentPassword` and `save`.
- **Added:** every row is its own exported widget (`AccountSignInTile`, `AccountUpgradeGuestTile`, `AccountVerifyEmailTile`, `AccountChangePasswordTile`, `AccountSignOutTile`, `AccountDeleteTile`), and the user tile, legal rows, dialogs and state components are exported too, to show one alone or build another section. `AccountSettingsView` is built from them and looks the same.
- **Added:** a row to delete the account, which asks first, when the adapter has `accountDeletion`.
- **Added:** the terms of service and privacy policy rows, from `AuthViewSettings.legalOf`, opening each document as the sign-in pages do.
- **Breaking:** `AccountSettingsTextsEntity` requires `deleteAccount`, `deleteYourAccount` and `yourAccountWillBeDeletedForGood`.

## 0.1.0

- `AccountSettingsView`, with its store, controller and texts: who is signed in, guest upgrade, email verification, password change and sign out.
