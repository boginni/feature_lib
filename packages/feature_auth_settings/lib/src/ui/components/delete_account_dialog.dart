import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key, required this.texts});

  final AccountSettingsTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(texts.deleteYourAccount),
      content: Text(texts.yourAccountWillBeDeletedForGood),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(texts.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(texts.deleteAccount),
        ),
      ],
    );
  }
}
