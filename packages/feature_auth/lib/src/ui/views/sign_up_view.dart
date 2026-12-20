import '../components/auth_failure_banner_component.dart';

import '../components/auth_heading_component.dart';
import '../components/auth_legal_notice_component.dart';
import '../components/auth_page_component.dart';
import '../components/auth_submit_button_component.dart';
import '../components/email_field_component.dart';
import '../components/new_password_fields_component.dart';
import '../controllers/auth_legal_controller.dart';
import '../controllers/sign_up_controller.dart';
import '../controllers/sign_up_store.dart';
import '../entities/auth_navigator.dart';
import '../entities/auth_view_settings.dart';
import 'auth_navigation_extension.dart';
import 'package:flutter/material.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({
    super.key,
    required this.controller,
    required this.settings,
  });

  final SignUpController controller;
  final AuthViewSettings settings;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  SignUpController get controller => widget.controller;

  SignUpStore get store => controller.store;

  AuthNavigator get navigator => widget.settings.navigator;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> onSubmit() async {
    final user = await controller.signUp();

    if (!mounted || user == null) {
      return;
    }

    navigator.openDestination(
      context,
      controller.destinationSettings.destinationFor(user),
      user,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.settings.textsOf(context);
    final legal = widget.settings.legalOf?.call(context);

    return AuthPageComponent(
      settings: widget.settings,
      child: ListenableBuilder(
        listenable: Listenable.merge([store, store.submission]),
        builder: (context, child) {
          final isSubmitting = store.submission.isSubmitting;

          return AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthHeadingComponent(
                  title: texts.createAccount,
                  description: controller.isUpgradingGuest
                      ? texts.createAnAccountToKeepYourData
                      : null,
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
                ),
                const SizedBox(height: 12),
                NewPasswordFieldsComponent(
                  passwordController: store.passwordController,
                  confirmationController: store.confirmationController,
                  passwordLabel: texts.password,
                  fieldErrors: store.fieldErrors,
                  texts: texts,
                  isPasswordVisible: store.isPasswordVisible,
                  onToggleVisibility: controller.togglePasswordVisibility,
                  onSubmitted: onSubmit,
                ),
                const SizedBox(height: 24),
                AuthSubmitButtonComponent(
                  label: texts.createAccount,
                  isSubmitting: isSubmitting,
                  onPressed: onSubmit,
                ),
                if (controller.isUpgradingGuest == false) ...[
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: isSubmitting
                        ? null
                        : () => navigator.openSignIn(context),
                    child: Text(texts.iAlreadyHaveAnAccount),
                  ),
                ],
                if (legal != null) ...[
                  const SizedBox(height: 24),
                  AuthLegalNoticeComponent(
                    legal: legal,
                    onOpenDocument: AuthLegalController(
                      widget.settings.urlOpener,
                      legal: legal,
                      canShowWebPages: widget.settings.webPageBuilder != null,
                    ).open,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
