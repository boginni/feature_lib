import 'package:flutter/material.dart';

import '../controllers/auth_submission_store.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_failure_banner_component.dart';
import 'auth_heading_component.dart';
import 'auth_submit_button_component.dart';

class EmailVerificationWaitingComponent extends StatelessWidget {
  const EmailVerificationWaitingComponent({
    super.key,
    required this.email,
    required this.submission,
    required this.texts,
    required this.onCheckVerification,
    required this.onResend,
    required this.onSignOut,
  });

  final String email;
  final AuthSubmissionStore submission;
  final AuthTextsEntity texts;
  final VoidCallback onCheckVerification;
  final VoidCallback onResend;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final isSubmitting = submission.isSubmitting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeadingComponent(
          title: texts.verifyYourEmail,
          description: texts.openTheVerificationLinkSentToX(email),
        ),
        const SizedBox(height: 24),
        AuthFailureBannerComponent(
          reason: submission.failureReason,
          detail: submission.failureDetail,
          texts: texts,
        ),
        AuthSubmitButtonComponent(
          label: texts.iVerifiedMyEmail,
          isSubmitting: isSubmitting,
          onPressed: onCheckVerification,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: isSubmitting ? null : onResend,
          child: Text(texts.resendEmail),
        ),
        TextButton(
          onPressed: isSubmitting ? null : onSignOut,
          child: Text(texts.signOut),
        ),
      ],
    );
  }
}
