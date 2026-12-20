import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../controllers/account_settings_store.dart';
import '../entities/account_settings_texts_entity.dart';

/// Pops `true` once [onSave] has changed the password.
class ChangePasswordDialog extends StatelessWidget {
  const ChangePasswordDialog({
    super.key,
    required this.store,
    required this.texts,
    required this.authTexts,
    required this.onSave,
    required this.onToggleVisibility,
  });

  final AccountSettingsStore store;
  final AccountSettingsTextsEntity texts;
  final AuthTextsEntity authTexts;
  final Future<bool> Function() onSave;
  final VoidCallback onToggleVisibility;

  Future<void> save(BuildContext context) async {
    final isSaved = await onSave();

    if (isSaved && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, store.dialogSubmission]),
      builder: (context, child) {
        final submission = store.dialogSubmission;
        final isCurrentPasswordEmpty = store.passwordFieldErrors.contains(
          AuthFieldErrorEnum.passwordCannotBeEmpty,
        );

        return AlertDialog(
          title: Text(texts.changePassword),
          content: SingleChildScrollView(
            child: AutofillGroup(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  PasswordFieldComponent(
                    controller: store.currentPasswordController,
                    label: texts.currentPassword,
                    error: isCurrentPasswordEmpty
                        ? AuthFieldErrorEnum.passwordCannotBeEmpty
                        : null,
                    texts: authTexts,
                    isPasswordVisible: store.isPasswordVisible,
                    onToggleVisibility: onToggleVisibility,
                    autofillHint: AutofillHints.password,
                  ),
                  NewPasswordFieldsComponent(
                    passwordController: store.newPasswordController,
                    confirmationController: store.confirmationController,
                    passwordLabel: authTexts.newPassword,
                    fieldErrors: store.passwordFieldErrors,
                    texts: authTexts,
                    isPasswordVisible: store.isPasswordVisible,
                    onToggleVisibility: onToggleVisibility,
                    onSubmitted: () => save(context),
                  ),
                  AuthFailureBannerComponent(
                    reason: submission.failureReason,
                    detail: submission.failureDetail,
                    texts: authTexts,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(texts.cancel),
            ),
            FilledButton(
              onPressed: submission.isSubmitting ? null : () => save(context),
              child: Text(authTexts.saveNewPassword),
            ),
          ],
        );
      },
    );
  }
}
