import 'package:flutter/material.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../../domain/entities/one_time_code_channel_enum.dart';
import '../controllers/one_time_code_store.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_failure_banner_component.dart';
import 'auth_heading_component.dart';
import 'auth_submit_button_component.dart';
import 'email_field_component.dart';

class OneTimeCodeRequestComponent extends StatelessWidget {
  const OneTimeCodeRequestComponent({
    super.key,
    required this.store,
    required this.channel,
    required this.texts,
    required this.onSubmit,
    required this.onBackToSignIn,
  });

  final OneTimeCodeStore store;
  final OneTimeCodeChannelEnum channel;
  final AuthTextsEntity texts;
  final VoidCallback onSubmit;
  final VoidCallback onBackToSignIn;

  @override
  Widget build(BuildContext context) {
    const phoneError = AuthFieldErrorEnum.invalidPhoneNumber;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeadingComponent(
          title: texts.signInWithACode,
          description: switch (channel) {
            OneTimeCodeChannelEnum.email => texts.enterYourEmailToReceiveACode,
            OneTimeCodeChannelEnum.phone =>
              texts.enterYourPhoneNumberToReceiveACode,
          },
        ),
        const SizedBox(height: 24),
        AuthFailureBannerComponent(
          reason: store.submission.failureReason,
          detail: store.submission.failureDetail,
          texts: texts,
        ),
        switch (channel) {
          OneTimeCodeChannelEnum.email => EmailFieldComponent(
            controller: store.destinationController,
            fieldErrors: store.fieldErrors,
            texts: texts,
            textInputAction: TextInputAction.done,
            onSubmitted: onSubmit,
          ),
          OneTimeCodeChannelEnum.phone => TextField(
            controller: store.destinationController,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              labelText: texts.phoneNumber,
              hintText: texts.phoneNumberExample,
              errorText: store.fieldErrors.contains(phoneError)
                  ? texts.fieldError(phoneError)
                  : null,
            ),
          ),
        },
        const SizedBox(height: 24),
        AuthSubmitButtonComponent(
          label: texts.sendCode,
          isSubmitting: store.submission.isSubmitting,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 12),
        TextButton(onPressed: onBackToSignIn, child: Text(texts.backToSignIn)),
      ],
    );
  }
}
