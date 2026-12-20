import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

/// A null [onTap] shows the row disabled, as while something is being sent.
class AccountSignInTile extends StatelessWidget {
  const AccountSignInTile({
    super.key,
    required this.texts,
    required this.authTexts,
    required this.onTap,
  });

  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionSettingTile(
      title: authTexts.signIn,
      subtitle: texts.youAreNotSignedIn,
      icon: Icons.login,
      onTap: onTap,
    );
  }
}
