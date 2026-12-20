import 'package:flutter/material.dart';

import '../../domain/entities/auth_field_error_enum.dart';
import '../controllers/sign_in_store.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_submit_button_component.dart';
import 'email_field_component.dart';
import 'password_field_component.dart';

class SignInFormComponent extends StatelessWidget {
  const SignInFormComponent({
    super.key,
    required this.store,
    required this.texts,
    required this.canRecoverPassword,
    required this.onToggleVisibility,
    this.onRememberChanged,
    required this.onSubmit,
    required this.onForgotPassword,
    required this.onCreateAccount,
  });

  final SignInStore store;
  final AuthTextsEntity texts;
  final bool canRecoverPassword;
  final VoidCallback onToggleVisibility;

  /// Null hides "Remember me" (the adapter has no `rememberSession`).
  final ValueChanged<bool>? onRememberChanged;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    const passwordError = AuthFieldErrorEnum.passwordCannotBeEmpty;
    final isSubmitting = store.submission.isSubmitting;
    final onRememberChanged = this.onRememberChanged;

    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          EmailFieldComponent(
            controller: store.emailController,
            fieldErrors: store.fieldErrors,
            texts: texts,
          ),
          PasswordFieldComponent(
            controller: store.passwordController,
            label: texts.password,
            error: store.fieldErrors.contains(passwordError)
                ? passwordError
                : null,
            texts: texts,
            isPasswordVisible: store.isPasswordVisible,
            onToggleVisibility: onToggleVisibility,
            autofillHint: AutofillHints.password,
            textInputAction: TextInputAction.done,
            onSubmitted: onSubmit,
          ),
          Row(
            children: [
              if (onRememberChanged != null)
                Expanded(
                  child: CheckboxListTile(
                    value: store.isRemembering,
                    onChanged: isSubmitting
                        ? null
                        : (isRemembering) =>
                              onRememberChanged(isRemembering ?? true),
                    title: Text(texts.rememberMe),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                )
              else
                const Spacer(),
              if (canRecoverPassword)
                TextButton(
                  onPressed: isSubmitting ? null : onForgotPassword,
                  child: Text(texts.forgotPassword),
                ),
            ],
          ),
          AuthSubmitButtonComponent(
            label: texts.signIn,
            isSubmitting: isSubmitting,
            onPressed: onSubmit,
          ),
          TextButton(
            onPressed: isSubmitting ? null : onCreateAccount,
            child: Text(texts.iDoNotHaveAnAccount),
          ),
        ],
      ),
    );
  }
}
