import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

class AccountSettingsEmptyComponent extends StatelessWidget {
  const AccountSettingsEmptyComponent({
    super.key,
    required this.texts,
    required this.authTexts,
    required this.onSignIn,
  });

  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return SettingsGroupComponent(
      children: [
        ActionSettingTile(
          title: authTexts.signIn,
          subtitle: texts.youAreNotSignedIn,
          icon: Icons.login,
          onTap: onSignIn,
        ),
      ],
    );
  }
}
