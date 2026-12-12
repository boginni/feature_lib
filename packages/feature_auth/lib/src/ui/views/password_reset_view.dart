import 'package:flutter/material.dart';

import '../components/auth_message_component.dart';
import '../components/auth_page_component.dart';
import '../components/password_reset_form_component.dart';
import '../controllers/password_reset_controller.dart';
import '../controllers/password_reset_store.dart';
import '../entities/auth_navigator.dart';
import '../entities/auth_view_settings.dart';

class PasswordResetView extends StatefulWidget {
  const PasswordResetView({
    super.key,
    required this.controller,
    required this.settings,
  });

  final PasswordResetController controller;
  final AuthViewSettings settings;

  @override
  State<PasswordResetView> createState() => _PasswordResetViewState();
}

class _PasswordResetViewState extends State<PasswordResetView> {
  PasswordResetController get controller => widget.controller;

  PasswordResetStore get store => controller.store;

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

  @override
  Widget build(BuildContext context) {
    final texts = widget.settings.textsOf(context);

    return AuthPageComponent(
      settings: widget.settings,
      child: ListenableBuilder(
        listenable: Listenable.merge([store, store.submission]),
        builder: (context, child) {
          return switch (store.state) {
            PasswordResetStoreInitialState() => PasswordResetFormComponent(
              store: store,
              texts: texts,
              onToggleVisibility: controller.togglePasswordVisibility,
              onSubmit: controller.saveNewPassword,
            ),
            PasswordResetStoreInvalidParamsState() => AuthMessageComponent(
              icon: Icons.link_off,
              title: texts.invalidLink,
              description: texts.thisLinkIsInvalidOrHasExpired,
              actionLabel: texts.recoverPassword,
              onAction: () => navigator.openPasswordRecovery(context),
            ),
            PasswordResetStoreSuccessState() => AuthMessageComponent(
              icon: Icons.check_circle_outline,
              title: texts.passwordChanged,
              description: texts.yourPasswordWasChanged,
              actionLabel: texts.signIn,
              onAction: () => navigator.openSignIn(context),
            ),
          };
        },
      ),
    );
  }
}
