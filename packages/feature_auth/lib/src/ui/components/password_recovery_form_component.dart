import 'package:flutter/material.dart';

import '../controllers/password_recovery_store.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_failure_banner_component.dart';
import 'auth_heading_component.dart';
import 'auth_submit_button_component.dart';
import 'email_field_component.dart';

class PasswordRecoveryFormComponent extends StatelessWidget {
  const PasswordRecoveryFormComponent({
    super.key,
    required this.store,
    required this.texts,
    required this.onSubmit,
    required this.onBackToSignIn,
  });

  final PasswordRecoveryStore store;
  final AuthTextsEntity texts;
  final VoidCallback onSubmit;
  final VoidCallback onBackToSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeadingComponent(
          title: texts.recoverPassword,
          description: texts.enterYourEmailToReceiveAResetLink,
        ),
        const SizedBox(height: 24),
        AuthFailureBannerComponent(
          reason: store.submission.failureReason,
          detail: store.submission.failureDetail,
          texts: texts,
        ),
        EmailFieldComponent(
          controller: store.emailController,
          fieldErrors: store.fieldErrors,
          texts: texts,
          textInputAction: TextInputAction.done,
          onSubmitted: onSubmit,
        ),
        const SizedBox(height: 24),
        AuthSubmitButtonComponent(
          label: texts.sendLink,
          isSubmitting: store.submission.isSubmitting,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: onBackToSignIn, child: Text(texts.backToSignIn)),
      ],
    );
  }
}
