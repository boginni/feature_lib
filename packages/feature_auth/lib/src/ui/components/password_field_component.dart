import 'package:flutter/material.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../entities/auth_texts_entity.dart';

class PasswordFieldComponent extends StatelessWidget {
  const PasswordFieldComponent({
    super.key,
    required this.controller,
    required this.label,
    required this.error,
    required this.texts,
    required this.isPasswordVisible,
    required this.onToggleVisibility,
    required this.autofillHint,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final AuthFieldErrorEnum? error;
  final AuthTextsEntity texts;
  final bool isPasswordVisible;
  final VoidCallback onToggleVisibility;
  final String autofillHint;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final error = this.error;

    return TextField(
      controller: controller,
      obscureText: !isPasswordVisible,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [autofillHint],
      textInputAction: textInputAction,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: label,
        errorText: error == null ? null : texts.fieldError(error),
        suffixIcon: IconButton(
          tooltip: isPasswordVisible ? texts.hidePassword : texts.showPassword,
          onPressed: onToggleVisibility,
          icon: Icon(
            isPasswordVisible ? Icons.visibility_off : Icons.visibility,
          ),
        ),
      ),
    );
  }
}
