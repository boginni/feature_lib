import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

class GuestSignOutDialog extends StatelessWidget {
  const GuestSignOutDialog({
    super.key,
    required this.texts,
    required this.authTexts,
  });

  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(texts.signOutAndLoseYourData),
      content: Text(texts.createAnAccountBeforeSigningOut),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(authTexts.signOut),
        ),
      ],
    );
  }
}
