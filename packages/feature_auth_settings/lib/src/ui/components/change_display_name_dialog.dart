import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../controllers/account_settings_store.dart';
import '../entities/account_settings_texts_entity.dart';

/// Pops `true` once [onSave] has saved the name.
class ChangeDisplayNameDialog extends StatelessWidget {
  const ChangeDisplayNameDialog({
    super.key,
    required this.store,
    required this.texts,
    required this.authTexts,
    required this.onSave,
  });

  final AccountSettingsStore store;
  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final Future<bool> Function() onSave;

  String? validateName(String? name) {
    final isNameEmpty = (name ?? '').trim().isEmpty;

    return isNameEmpty ? texts.nameCannotBeEmpty : null;
  }

  Future<void> save(BuildContext context) async {
    final isSaved = await onSave();

    if (isSaved && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store.dialogSubmission,
      builder: (context, child) {
        final submission = store.dialogSubmission;

        return AlertDialog(
          title: Text(texts.changeName),
          content: Form(
            key: store.nameFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                TextFormField(
                  controller: store.nameController,
                  enabled: !submission.isSubmitting,
                  autofocus: true,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(labelText: texts.name),
                  validator: validateName,
                  onFieldSubmitted: (_) => save(context),
                ),
                AuthFailureBannerComponent(
                  reason: submission.failureReason,
                  detail: submission.failureDetail,
                  texts: authTexts,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(texts.cancel),
            ),
            FilledButton(
              onPressed: submission.isSubmitting ? null : () => save(context),
              child: Text(texts.save),
            ),
          ],
        );
      },
    );
  }
}
