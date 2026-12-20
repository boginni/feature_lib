import 'package:flutter/material.dart';

import '../components/auth_message_component.dart';
import '../components/auth_page_component.dart';
import '../components/email_verification_waiting_component.dart';
import '../controllers/email_verification_controller.dart';
import '../controllers/email_verification_store.dart';
import '../entities/auth_navigator.dart';
import '../entities/auth_view_settings.dart';

class EmailVerificationView extends StatefulWidget {
  const EmailVerificationView({
    super.key,
    required this.controller,
    required this.settings,
  });

  final EmailVerificationController controller;
  final AuthViewSettings settings;

  @override
  State<EmailVerificationView> createState() => _EmailVerificationViewState();
}

class _EmailVerificationViewState extends State<EmailVerificationView> {
  EmailVerificationController get controller => widget.controller;

  EmailVerificationStore get store => controller.store;

  AuthNavigator get navigator => widget.settings.navigator;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.init());
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> onCheckVerification() async {
    final isVerificationSettled = await controller.checkVerification();
    final hasFailed = store.submission.failureReason != null;
    final isAlreadyAnswered = isVerificationSettled || hasFailed;

    if (!mounted || isAlreadyAnswered) {
      return;
    }

    _showMessage(widget.settings.textsOf(context).emailNotVerifiedYet);
  }

  Future<void> onResend() async {
    final wasEmailSent = await controller.resendEmail();

    if (!mounted) {
      return;
    }

    if (wasEmailSent) {
      _showMessage(widget.settings.textsOf(context).emailSent);
    }
  }

  Future<void> onSignOut() async {
    final isSignedOut = await controller.signOut();

    if (!mounted) {
      return;
    }

    if (isSignedOut) {
      navigator.openSignIn(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = widget.settings.textsOf(context);

    return AuthPageComponent(
      settings: widget.settings,
      child: ListenableBuilder(
        listenable: Listenable.merge([store, store.submission]),
        builder: (context, child) {
          return switch (store.state) {
            EmailVerificationStoreInitialState() => const SizedBox.shrink(),
            EmailVerificationStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            EmailVerificationStoreSuccessState(
              :final user?,
              isVerified: false,
            ) =>
              EmailVerificationWaitingComponent(
                email: user.email,
                submission: store.submission,
                texts: texts,
                onCheckVerification: onCheckVerification,
                onResend: onResend,
                onSignOut: onSignOut,
              ),
            EmailVerificationStoreSuccessState(:final user) =>
              AuthMessageComponent(
                icon: Icons.verified_outlined,
                title: texts.emailVerified,
                description: texts.yourEmailIsVerified,
                actionLabel: user == null
                    ? texts.signIn
                    : texts.continueToTheApp,
                onAction: () => user == null
                    ? navigator.openSignIn(context)
                    : navigator.openHome(context, user),
              ),
            EmailVerificationStoreEmptyState() => AuthMessageComponent(
              icon: Icons.lock_outline,
              title: texts.verifyYourEmail,
              description: texts.signInToVerifyYourEmail,
              actionLabel: texts.signIn,
              onAction: () => navigator.openSignIn(context),
            ),
            EmailVerificationStoreFailureState(:final reason) =>
              AuthMessageComponent(
                icon: Icons.error_outline,
                title: texts.verifyYourEmail,
                description: texts.failure(reason),
                actionLabel: texts.tryAgain,
                onAction: controller.showCurrentUser,
              ),
          };
        },
      ),
    );
  }
}
