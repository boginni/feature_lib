import '../../domain/entities/auth_user_entity.dart';

import '../components/auth_failure_banner_component.dart';
import '../components/auth_heading_component.dart';
import '../components/auth_legal_notice_component.dart';
import '../components/auth_page_component.dart';
import '../components/sign_in_alternatives_component.dart';
import '../components/sign_in_form_component.dart';
import '../controllers/auth_legal_controller.dart';
import '../controllers/sign_in_controller.dart';
import '../controllers/sign_in_store.dart';
import '../entities/auth_navigator.dart';
import '../entities/auth_view_settings.dart';
import 'auth_navigation_extension.dart';
import 'package:flutter/material.dart';

class SignInView extends StatefulWidget {
  const SignInView({
    super.key,
    required this.controller,
    required this.settings,
  });

  final SignInController controller;
  final AuthViewSettings settings;

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  SignInController get controller => widget.controller;

  SignInStore get store => controller.store;

  AuthNavigator get navigator => widget.settings.navigator;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> authenticate(Future<AuthUserEntity?> Function() request) async {
    final user = await request();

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
          final adapter = controller.adapter;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHeadingComponent(title: texts.signIn),
              const SizedBox(height: 24),
              AuthFailureBannerComponent(
                reason: store.submission.failureReason,
                detail: store.submission.failureDetail,
                texts: texts,
              ),
              if (adapter.emailPassword != null) ...[
                SignInFormComponent(
                  store: store,
                  texts: texts,
                  canRecoverPassword: adapter.passwordRecovery != null,
                  onToggleVisibility: controller.togglePasswordVisibility,
                  onRememberChanged: adapter.rememberSession == null
                      ? null
                      : controller.setRemembering,
                  onSubmit: () => authenticate(controller.signIn),
                  onForgotPassword: () =>
                      navigator.openPasswordRecovery(context),
                  onCreateAccount: () => navigator.openSignUp(context),
                ),
                const SizedBox(height: 12),
              ],
              SignInAlternativesComponent(
                settings: widget.settings,
                providers: adapter.provider?.providers ?? const [],
                canUseOneTimeCode: adapter.oneTimeCode != null,
                canContinueAsGuest: adapter.guest != null,
                isSubmitting: store.submission.isSubmitting,
                onProviderSelected: (provider) => authenticate(
                  () => controller.signInWithProvider(provider),
                ),
                onOneTimeCode: () => navigator.openOneTimeCode(context),
                onContinueAsGuest: () =>
                    authenticate(controller.continueAsGuest),
              ),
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
          );
        },
      ),
    );
  }
}
