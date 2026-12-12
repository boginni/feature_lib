import 'package:flutter/material.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../entities/auth_texts_entity.dart';

class EmailFieldComponent extends StatelessWidget {
  const EmailFieldComponent({
    super.key,
    required this.controller,
    required this.fieldErrors,
    required this.texts,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final Set<AuthFieldErrorEnum> fieldErrors;
  final AuthTextsEntity texts;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    const error = AuthFieldErrorEnum.invalidEmail;

    return TextField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: texts.email,
        errorText: fieldErrors.contains(error) ? texts.fieldError(error) : null,
      ),
    );
  }
}
