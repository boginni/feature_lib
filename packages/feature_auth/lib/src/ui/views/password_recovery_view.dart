import 'package:flutter/material.dart';

import '../components/auth_message_component.dart';
import '../components/auth_page_component.dart';
import '../components/password_recovery_form_component.dart';
import '../controllers/password_recovery_controller.dart';
import '../controllers/password_recovery_store.dart';
import '../entities/auth_navigator.dart';
import '../entities/auth_view_settings.dart';

class PasswordRecoveryView extends StatefulWidget {
  const PasswordRecoveryView({
    super.key,
    required this.controller,
    required this.settings,
  });

  final PasswordRecoveryController controller;
  final AuthViewSettings settings;

  @override
  State<PasswordRecoveryView> createState() => _PasswordRecoveryViewState();
}

class _PasswordRecoveryViewState extends State<PasswordRecoveryView> {
  PasswordRecoveryController get controller => widget.controller;

  PasswordRecoveryStore get store => controller.store;

  AuthNavigator get navigator => widget.settings.navigator;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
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
            PasswordRecoveryStoreInitialState() =>
              PasswordRecoveryFormComponent(
                store: store,
                texts: texts,
                onSubmit: controller.sendResetLink,
                onBackToSignIn: () => navigator.openSignIn(context),
              ),
            PasswordRecoveryStoreSuccessState(:final email) =>
              AuthMessageComponent(
                icon: Icons.mark_email_read_outlined,
                title: texts.checkYourEmail,
                description: texts.ifXHasAnAccountWeSentAResetLink(email),
                actionLabel: texts.backToSignIn,
                onAction: () => navigator.openSignIn(context),
              ),
          };
        },
      ),
    );
  }
}
