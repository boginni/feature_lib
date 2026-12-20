import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

/// A null [onTap] shows the row disabled, as while something is being sent.
class AccountDeleteTile extends StatelessWidget {
  const AccountDeleteTile({
    super.key,
    required this.texts,
    required this.onTap,
  });

  final AccountSettingsTextsEntity texts;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionSettingTile(
      title: texts.deleteAccount,
      icon: Icons.delete_forever_outlined,
      onTap: onTap,
    );
  }
}
