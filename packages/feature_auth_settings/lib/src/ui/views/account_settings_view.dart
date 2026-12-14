import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../components/account_settings_empty_component.dart';
import '../components/account_settings_failure_component.dart';
import '../components/account_settings_loading_component.dart';
import '../components/account_settings_success_component.dart';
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

    if (!mounted || !wasEmailSent) {
      return;
    }

    final authTexts = widget.authSettings.textsOf(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(authTexts.emailSent)),
    );
  }

  Future<void> onSignOut(AuthUserEntity user) async {
    final isConfirmed = !user.isGuest || await _confirmGuestSignOut();

    if (!isConfirmed) {
      return;
    }

    await controller.signOut();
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

    return ListenableBuilder(
      listenable: Listenable.merge([store, store.submission]),
      builder: (context, child) {
        return switch (store.state) {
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
              onChangePassword: controller.canChangePassword(user)
                  ? () => onChangePassword(user)
                  : null,
              onSignOut: () => onSignOut(user),
            ),
          AccountSettingsStoreFailureState(:final reason) =>
            AccountSettingsFailureComponent(
              reason: reason,
              texts: widget.texts,
              authTexts: authTexts,
              onTryAgain: controller.init,
            ),
        };
      },
    );
  }
}
