import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

/// A null [onTap] shows the row disabled, as while something is being sent.
class AccountChangePasswordTile extends StatelessWidget {
  const AccountChangePasswordTile({
    super.key,
    required this.texts,
    required this.email,
    required this.onTap,
  });

  final AccountSettingsTextsEntity texts;

  /// Where the reset link goes.
  final String email;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionSettingTile(
      title: texts.changePassword,
      subtitle: texts.weWillSendALinkToX(email),
      icon: Icons.lock_reset,
      trailingIcon: Icons.send_outlined,
      onTap: onTap,
    );
  }
}
