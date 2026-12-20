import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';
import 'account_sign_in_tile.dart';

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
        AccountSignInTile(
          texts: texts,
          authTexts: authTexts,
          onTap: onSignIn,
        ),
      ],
    );
  }
}
