import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

class AccountSettingsFailureComponent extends StatelessWidget {
  const AccountSettingsFailureComponent({
    super.key,
    required this.reason,
    required this.texts,
    required this.authTexts,
    required this.onTryAgain,
  });

  final AuthFailureReasonEnum reason;
  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    return SettingsGroupComponent(
      children: [
        SettingTileComponent(
          title: texts.account,
          error: authTexts.failure(reason),
          icon: Icons.error_outline,
          control: TextButton(
            onPressed: onTryAgain,
            child: Text(authTexts.tryAgain),
          ),
        ),
      ],
    );
  }
}
