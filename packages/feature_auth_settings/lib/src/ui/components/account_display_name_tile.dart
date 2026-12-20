import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

/// A null [onTap] shows the row disabled, as while something is being sent.
class AccountDisplayNameTile extends StatelessWidget {
  const AccountDisplayNameTile({
    super.key,
    required this.texts,
    required this.displayName,
    required this.onTap,
  });

  final AccountSettingsTextsEntity texts;
  final String displayName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasDisplayName = displayName.isNotEmpty;

    return ActionSettingTile(
      title: texts.name,
      subtitle: hasDisplayName ? displayName : null,
      icon: Icons.badge_outlined,
      trailingIcon: Icons.edit_outlined,
      onTap: onTap,
    );
  }
}
