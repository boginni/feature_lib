# feature_auth_settings

The account section of a settings page, over any `AuthAdapter` from `feature_auth` and with the rows of `feature_settings_components`. It follows the session by itself: signing in or out anywhere in the app changes it.

It is not a `SettingsPlugin`: an account lives in the session, not among the saved settings, so `feature_settings` isn't needed.

| Signed in as | Rows |
| --- | --- |
| No one | Sign in |
| A guest | Create an account (with `adapter.guest` and `onUpgradeGuest`), sign out, which asks first |
| A user | Name, email or phone, and photo; verify the email (with `adapter.emailVerification`, until verified); change the password (with `adapter.emailPassword` and `adapter.passwordRecovery`); sign out; delete the account (with `adapter.accountDeletion`), which asks first |

The terms of service and privacy policy from `authSettings.legalOf` follow as rows, signed in or not. Set them once there: the sign-in pages show the same documents, opened the same way.

A row appears only when the adapter has its contract.

## Using it

```dart
final store = AccountSettingsStore();
final controller = AccountSettingsController(authAdapter, store: store);

SettingsSectionEntity(
  id: 'account',
  title: l10n.account,
  icon: Icons.person_outline,
  children: [
    AccountSettingsView(
      controller: controller,
      authSettings: authViewSettings, // the same one the sign-in pages take
      texts: accountSettingsTexts,
      onUpgradeGuest: () => context.pushRoute(SignUpRoute(isUpgradingGuest: true)),
    ),
  ],
)
```

**The settings page owns the store:** it calls `controller.init()` after the first frame and `store.dispose()` when it closes. The view does neither, as layouts build and drop their sections while the user moves between them.

In this repository's app, `lib/src/ui/settings/` is the page and `lib/src/ui/auth/app_account_settings_texts.dart` the texts. Copy them with their keys from `app_l10n`.

## Using one row on its own

Every row is exported, to put one alone on a page or to build your own section. Each takes its texts and an `onTap`; a null `onTap` shows it disabled.

| Widget | Row | Action, through `AccountSettingsController` |
| --- | --- | --- |
| `AccountUserTile` | Name, email or phone, and photo | — |
| `AccountSignInTile` | Sign in | `authSettings.navigator.openSignIn(context)` |
| `AccountUpgradeGuestTile` | Create an account | your guest upgrade route; show it when `canUpgradeGuest(user)` |
| `AccountVerifyEmailTile` | Verify the email | `authSettings.navigator.openEmailVerification(context)`; when `canVerifyEmail(user)` |
| `AccountDisplayNameTile` | The name, to change it | `startDisplayNameChange(user)`, then `ChangeDisplayNameDialog` with `onSave: changeDisplayName`; when `canChangeDisplayName` |
| `AccountPasswordChangeTile` | Change the password in the app | `startPasswordChange()`, then `ChangePasswordDialog` with `onSave: changePassword`; when `canChangePasswordInApp(user)` |
| `AccountChangePasswordTile` | Change the password by email | `sendPasswordResetEmail(user.email)`; when `canChangePassword(user)` and not `canChangePasswordInApp(user)` |
| `AccountSignOutTile` | Sign out | `signOut()`, after `GuestSignOutDialog` for a guest |
| `AccountDeleteTile` | Delete the account | `deleteAccount()`, after `DeleteAccountDialog`; when `canDeleteAccount` |
| `AccountLegalComponent` | The terms and privacy rows | `AuthLegalController(...).open` |

Put them in a `SettingsGroupComponent` for the card around them. Alone, they don't do what `AccountSettingsView` does for you:
- **Follow the session:** call `controller.init()` and read the user from `store.state` (`AccountSettingsStoreSuccessState`), in a `ListenableBuilder` over `store`.
- **Ask first:** show the dialog, then call the controller.
- **Show what went wrong:** `AuthFailureBannerComponent(reason: store.submission.failureReason, texts: authTexts)`, and pass a null `onTap` while `store.submission.isSubmitting`.

```dart
AccountDeleteTile(
  texts: texts,
  onTap: () async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return DeleteAccountDialog(texts: texts);
      },
    );

    if (isConfirmed ?? false) {
      await controller.deleteAccount();
    }
  },
)
```

The state components (`AccountSettingsLoadingComponent`, `…EmptyComponent`, `…SuccessComponent`, `…FailureComponent`) are exported too, for a section laid out differently.

## Good to know

- Changing the password happens in the app, with the current one, when the adapter has `passwordChange`; otherwise it sends the reset link to the user's email. The session doesn't say how the user signed in, so someone who only used Google sees the row too.
- Signing out stays on the settings page. An app that requires an account sends the user to sign in from `auth.session.watchUser()`.
- Deleting the account removes the sign-in only. To delete the user's data on your server too, wrap the repository, so the data goes first, while the token still works:

  ```dart
  final auth = firebaseAuth.copyWith(
    accountDeletion: AppAccountDeletionRepository(myServer, firebaseAuth.accountDeletion!),
  );
  ```
- Firebase refuses to delete an account signed in a while ago: the page shows the `recentSignInRequired` failure, and the user signs out and in again.
