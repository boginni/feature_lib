import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';
import 'account_change_password_tile.dart';
import 'account_delete_tile.dart';
import 'account_display_name_tile.dart';
import 'account_password_change_tile.dart';
import 'account_sign_out_tile.dart';
import 'account_upgrade_guest_tile.dart';
import 'account_user_tile.dart';
import 'account_verify_email_tile.dart';

/// A null callback hides its row: the adapter or the user doesn't have it.
class AccountSettingsSuccessComponent extends StatelessWidget {
  const AccountSettingsSuccessComponent({
    super.key,
    required this.user,
    required this.submission,
    required this.texts,
    required this.authTexts,
    required this.onUpgradeGuest,
    required this.onVerifyEmail,
    required this.onChangeDisplayName,
    required this.onChangePassword,
    required this.onChangePasswordInApp,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final AuthUserEntity user;
  final AuthSubmissionStore submission;
  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final VoidCallback? onUpgradeGuest;
  final VoidCallback? onVerifyEmail;
  final VoidCallback? onChangeDisplayName;

  /// Sends the reset link; [onChangePasswordInApp] takes its place when set.
  final VoidCallback? onChangePassword;
  final VoidCallback? onChangePasswordInApp;
  final VoidCallback onSignOut;
  final VoidCallback? onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final isSubmitting = submission.isSubmitting;
    final onChangePasswordInApp = this.onChangePasswordInApp;
    final shouldShowPasswordResetLink =
        onChangePasswordInApp == null && onChangePassword != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthFailureBannerComponent(
          reason: submission.failureReason,
          texts: authTexts,
        ),
        SettingsGroupComponent(
          children: [
            AccountUserTile(user: user, texts: texts),
            if (onChangeDisplayName != null)
              AccountDisplayNameTile(
                texts: texts,
                displayName: user.displayName,
                onTap: isSubmitting ? null : onChangeDisplayName,
              ),
            if (onUpgradeGuest != null)
              AccountUpgradeGuestTile(
                authTexts: authTexts,
                onTap: isSubmitting ? null : onUpgradeGuest,
              ),
            if (onVerifyEmail != null)
              AccountVerifyEmailTile(
                authTexts: authTexts,
                onTap: isSubmitting ? null : onVerifyEmail,
              ),
            if (onChangePasswordInApp != null)
              AccountPasswordChangeTile(
                texts: texts,
                onTap: isSubmitting ? null : onChangePasswordInApp,
              ),
            if (shouldShowPasswordResetLink)
              AccountChangePasswordTile(
                texts: texts,
                email: user.email,
                onTap: isSubmitting ? null : onChangePassword,
              ),
            AccountSignOutTile(
              authTexts: authTexts,
              onTap: isSubmitting ? null : onSignOut,
            ),
            if (onDeleteAccount != null)
              AccountDeleteTile(
                texts: texts,
                onTap: isSubmitting ? null : onDeleteAccount,
              ),
          ],
        ),
      ],
    );
  }
}
