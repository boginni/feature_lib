import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

/// A null [onTap] shows the row disabled, as while something is being sent.
class AccountVerifyEmailTile extends StatelessWidget {
  const AccountVerifyEmailTile({
    super.key,
    required this.authTexts,
    required this.onTap,
  });

  final AuthTextsEntity authTexts;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionSettingTile(
      title: authTexts.verifyYourEmail,
      subtitle: authTexts.emailNotVerifiedYet,
      icon: Icons.mark_email_unread_outlined,
      onTap: onTap,
    );
  }
}
