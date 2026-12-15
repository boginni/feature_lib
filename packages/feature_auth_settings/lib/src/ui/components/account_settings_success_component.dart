import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';
import 'account_user_tile.dart';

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
    required this.onChangePassword,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final AuthUserEntity user;
  final AuthSubmissionStore submission;
  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final VoidCallback? onUpgradeGuest;
  final VoidCallback? onVerifyEmail;
  final VoidCallback? onChangePassword;
  final VoidCallback onSignOut;
  final VoidCallback? onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final isSubmitting = submission.isSubmitting;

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
            if (onUpgradeGuest != null)
              ActionSettingTile(
                title: authTexts.createAccount,
                subtitle: authTexts.createAnAccountToKeepYourData,
                icon: Icons.person_add_outlined,
                onTap: isSubmitting ? null : onUpgradeGuest,
              ),
            if (onVerifyEmail != null)
              ActionSettingTile(
                title: authTexts.verifyYourEmail,
                subtitle: authTexts.emailNotVerifiedYet,
                icon: Icons.mark_email_unread_outlined,
                onTap: isSubmitting ? null : onVerifyEmail,
              ),
            if (onChangePassword != null)
              ActionSettingTile(
                title: texts.changePassword,
                subtitle: texts.weWillSendALinkToX(user.email),
                icon: Icons.lock_reset,
                trailingIcon: Icons.send_outlined,
                onTap: isSubmitting ? null : onChangePassword,
              ),
            ActionSettingTile(
              title: authTexts.signOut,
              icon: Icons.logout,
              onTap: isSubmitting ? null : onSignOut,
            ),
            if (onDeleteAccount != null)
              ActionSettingTile(
                title: texts.deleteAccount,
                icon: Icons.delete_forever_outlined,
                onTap: isSubmitting ? null : onDeleteAccount,
              ),
          ],
        ),
      ],
    );
  }
}
