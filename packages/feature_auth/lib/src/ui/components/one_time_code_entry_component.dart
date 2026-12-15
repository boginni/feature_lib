import 'package:flutter/material.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../../domain/entities/one_time_code_challenge_entity.dart';
import '../../domain/entities/one_time_code_channel_enum.dart';
import '../controllers/one_time_code_store.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_failure_banner_component.dart';
import 'auth_heading_component.dart';
import 'auth_submit_button_component.dart';

class OneTimeCodeEntryComponent extends StatelessWidget {
  const OneTimeCodeEntryComponent({
    super.key,
    required this.store,
    required this.challenge,
    required this.channel,
    required this.texts,
    required this.onSubmit,
    required this.onResend,
    required this.onChangeDestination,
  });

  final OneTimeCodeStore store;
  final OneTimeCodeChallengeEntity challenge;
  final OneTimeCodeChannelEnum channel;
  final AuthTextsEntity texts;
  final VoidCallback onSubmit;
  final VoidCallback onResend;
  final VoidCallback onChangeDestination;

  @override
  Widget build(BuildContext context) {
    const codeError = AuthFieldErrorEnum.codeCannotBeEmpty;
    final isSubmitting = store.submission.isSubmitting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeadingComponent(
          title: texts.signInWithACode,
          description: texts.enterTheCodeSentToX(challenge.destination),
        ),
        const SizedBox(height: 24),
        AuthFailureBannerComponent(
          reason: store.submission.failureReason,
          detail: store.submission.failureDetail,
          texts: texts,
        ),
        TextField(
          controller: store.codeController,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onSubmit(),
          decoration: InputDecoration(
            labelText: texts.code,
            errorText: store.fieldErrors.contains(codeError)
                ? texts.fieldError(codeError)
                : null,
          ),
        ),
        const SizedBox(height: 24),
        AuthSubmitButtonComponent(
          label: texts.verifyCode,
          isSubmitting: isSubmitting,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: isSubmitting ? null : onResend,
          child: Text(texts.resendCode),
        ),
        TextButton(
          onPressed: isSubmitting ? null : onChangeDestination,
          child: Text(
            switch (channel) {
              OneTimeCodeChannelEnum.email => texts.useAnotherEmail,
              OneTimeCodeChannelEnum.phone => texts.useAnotherPhoneNumber,
            },
          ),
        ),
      ],
    );
  }
}
