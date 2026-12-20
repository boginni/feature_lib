import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../components/account_legal_component.dart';
import '../components/account_settings_empty_component.dart';
import '../components/account_settings_failure_component.dart';
import '../components/account_settings_loading_component.dart';
import '../components/account_settings_success_component.dart';
import '../components/change_display_name_dialog.dart';
import '../components/change_password_dialog.dart';
import '../components/delete_account_dialog.dart';
import '../components/guest_sign_out_dialog.dart';
import '../controllers/account_settings_controller.dart';
import '../controllers/account_settings_store.dart';
import '../entities/account_settings_texts_entity.dart';

/// Unlike the pages of feature_auth, it neither calls `controller.init()` nor
/// disposes the store: a settings page builds and drops its sections as the
/// user moves between them, so both belong to that page.
class AccountSettingsView extends StatefulWidget {
  const AccountSettingsView({
    super.key,
    required this.controller,
    required this.authSettings,
    required this.texts,
    this.onUpgradeGuest,
  });

  final AccountSettingsController controller;
  final AuthViewSettings authSettings;
  final AccountSettingsTextsEntity texts;
  final VoidCallback? onUpgradeGuest;

  @override
  State<AccountSettingsView> createState() => _AccountSettingsViewState();
}

class _AccountSettingsViewState extends State<AccountSettingsView> {
  AccountSettingsController get controller => widget.controller;

  AccountSettingsStore get store => controller.store;

  AuthNavigator get navigator => widget.authSettings.navigator;

  Future<void> onChangePassword(AuthUserEntity user) async {
    final wasEmailSent = await controller.sendPasswordResetEmail(user.email);

    if (!mounted) {
      return;
    }

    if (wasEmailSent) {
      final authTexts = widget.authSettings.textsOf(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authTexts.emailSent)),
      );
    }
  }

  Future<void> onChangeDisplayName(AuthUserEntity user) async {
    controller.startDisplayNameChange(user);

    await showDialog<bool>(
      context: context,
      builder: (context) {
        return ChangeDisplayNameDialog(
          store: store,
          texts: widget.texts,
          authTexts: widget.authSettings.textsOf(context),
          onSave: controller.changeDisplayName,
        );
      },
    );
  }

  Future<void> onChangePasswordInApp() async {
    controller.startPasswordChange();

    final isChanged = await showDialog<bool>(
      context: context,
      builder: (context) {
        return ChangePasswordDialog(
          store: store,
          texts: widget.texts,
          authTexts: widget.authSettings.textsOf(context),
          onSave: controller.changePassword,
          onToggleVisibility: controller.togglePasswordVisibility,
        );
      },
    );

    if (!mounted || isChanged != true) {
      return;
    }

    final authTexts = widget.authSettings.textsOf(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(authTexts.yourPasswordWasChanged)),
    );
  }

  Future<void> onSignOut(AuthUserEntity user) async {
    final isConfirmed = !user.isGuest || await _confirmGuestSignOut();

    if (isConfirmed == false) {
      return;
    }

    await controller.signOut();
  }

  Future<void> onDeleteAccount() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return DeleteAccountDialog(texts: widget.texts);
      },
    );

    if (isConfirmed ?? false) {
      await controller.deleteAccount();
    }
  }

  Future<bool> _confirmGuestSignOut() async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return GuestSignOutDialog(
          texts: widget.texts,
          authTexts: widget.authSettings.textsOf(context),
        );
      },
    );

    return isConfirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final authTexts = widget.authSettings.textsOf(context);
    final legal = widget.authSettings.legalOf?.call(context);

    return ListenableBuilder(
      listenable: Listenable.merge([store, store.submission]),
      builder: (context, child) {
        final state = store.state;
        final isLoaded =
            state is AccountSettingsStoreEmptyState ||
            state is AccountSettingsStoreSuccessState;
        final shouldHideLegal = legal == null || isLoaded == false;
        final stateComponent = switch (state) {
          AccountSettingsStoreInitialState() => const SizedBox.shrink(),
          AccountSettingsStoreLoadingState() =>
            const AccountSettingsLoadingComponent(),
          AccountSettingsStoreEmptyState() => AccountSettingsEmptyComponent(
            texts: widget.texts,
            authTexts: authTexts,
            onSignIn: () => navigator.openSignIn(context),
          ),
          AccountSettingsStoreSuccessState(:final user) =>
            AccountSettingsSuccessComponent(
              user: user,
              submission: store.submission,
              texts: widget.texts,
              authTexts: authTexts,
              onUpgradeGuest: controller.canUpgradeGuest(user)
                  ? widget.onUpgradeGuest
                  : null,
              onVerifyEmail: controller.canVerifyEmail(user)
                  ? () => navigator.openEmailVerification(context)
                  : null,
              onChangeDisplayName: controller.canChangeDisplayName
                  ? () => onChangeDisplayName(user)
                  : null,
              onChangePassword: controller.canChangePassword(user)
                  ? () => onChangePassword(user)
                  : null,
              onChangePasswordInApp: controller.canChangePasswordInApp(user)
                  ? onChangePasswordInApp
                  : null,
              onSignOut: () => onSignOut(user),
              onDeleteAccount: controller.canDeleteAccount
                  ? onDeleteAccount
                  : null,
            ),
          AccountSettingsStoreFailureState(:final reason) =>
            AccountSettingsFailureComponent(
              reason: reason,
              texts: widget.texts,
              authTexts: authTexts,
              onTryAgain: controller.init,
            ),
        };

        if (shouldHideLegal) {
          return stateComponent;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            stateComponent,
            const SizedBox(height: 16),
            AccountLegalComponent(
              legal: legal,
              onOpenDocument: AuthLegalController(
                widget.authSettings.urlOpener,
                legal: legal,
                canShowWebPages: widget.authSettings.webPageBuilder != null,
              ).open,
            ),
          ],
        );
      },
    );
  }
}
