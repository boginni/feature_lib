import 'package:flutter/material.dart';

import '../controllers/password_reset_store.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_failure_banner_component.dart';
import 'auth_heading_component.dart';
import 'auth_submit_button_component.dart';
import 'new_password_fields_component.dart';

class PasswordResetFormComponent extends StatelessWidget {
  const PasswordResetFormComponent({
    super.key,
    required this.store,
    required this.texts,
    required this.onToggleVisibility,
    required this.onSubmit,
  });

  final PasswordResetStore store;
  final AuthTextsEntity texts;
  final VoidCallback onToggleVisibility;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeadingComponent(title: texts.createANewPassword),
        const SizedBox(height: 24),
        AuthFailureBannerComponent(
          reason: store.submission.failureReason,
          detail: store.submission.failureDetail,
          texts: texts,
        ),
        NewPasswordFieldsComponent(
          passwordController: store.passwordController,
          confirmationController: store.confirmationController,
          passwordLabel: texts.newPassword,
          fieldErrors: store.fieldErrors,
          texts: texts,
          isPasswordVisible: store.isPasswordVisible,
          onToggleVisibility: onToggleVisibility,
          onSubmitted: onSubmit,
        ),
        const SizedBox(height: 24),
        AuthSubmitButtonComponent(
          label: texts.saveNewPassword,
          isSubmitting: store.submission.isSubmitting,
          onPressed: onSubmit,
        ),
      ],
    );
  }
}
