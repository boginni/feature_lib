import 'package:flutter/material.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../entities/auth_texts_entity.dart';
import 'password_field_component.dart';

class NewPasswordFieldsComponent extends StatelessWidget {
  const NewPasswordFieldsComponent({
    super.key,
    required this.passwordController,
    required this.confirmationController,
    required this.passwordLabel,
    required this.fieldErrors,
    required this.texts,
    required this.isPasswordVisible,
    required this.onToggleVisibility,
    required this.onSubmitted,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmationController;
  final String passwordLabel;
  final Set<AuthFieldErrorEnum> fieldErrors;
  final AuthTextsEntity texts;
  final bool isPasswordVisible;
  final VoidCallback onToggleVisibility;
  final VoidCallback onSubmitted;

  AuthFieldErrorEnum? _shownError(AuthFieldErrorEnum error) =>
      fieldErrors.contains(error) ? error : null;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        PasswordFieldComponent(
          controller: passwordController,
          label: passwordLabel,
          error: _shownError(AuthFieldErrorEnum.passwordTooShort),
          texts: texts,
          isPasswordVisible: isPasswordVisible,
          onToggleVisibility: onToggleVisibility,
          autofillHint: AutofillHints.newPassword,
        ),
        PasswordFieldComponent(
          controller: confirmationController,
          label: texts.confirmPassword,
          error: _shownError(AuthFieldErrorEnum.passwordsDoNotMatch),
          texts: texts,
          isPasswordVisible: isPasswordVisible,
          onToggleVisibility: onToggleVisibility,
          autofillHint: AutofillHints.newPassword,
          textInputAction: TextInputAction.done,
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}
