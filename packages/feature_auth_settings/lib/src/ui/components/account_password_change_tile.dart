import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

/// Changes the password in the app; `AccountChangePasswordTile` sends the
/// reset link instead. A null [onTap] shows the row disabled.
class AccountPasswordChangeTile extends StatelessWidget {
  const AccountPasswordChangeTile({
    super.key,
    required this.texts,
    required this.onTap,
  });

  final AccountSettingsTextsEntity texts;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionSettingTile(
      title: texts.changePassword,
      icon: Icons.password,
      trailingIcon: Icons.edit_outlined,
      onTap: onTap,
    );
  }
}
