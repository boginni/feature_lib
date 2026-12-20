import 'package:flutter/material.dart';

import '../../domain/entities/one_time_code_challenge_entity.dart';
import '../components/auth_page_component.dart';
import '../components/one_time_code_entry_component.dart';
import '../components/one_time_code_request_component.dart';
import '../controllers/one_time_code_controller.dart';
import '../controllers/one_time_code_store.dart';
import '../entities/auth_navigator.dart';
import '../entities/auth_view_settings.dart';
import 'auth_navigation_extension.dart';

class OneTimeCodeView extends StatefulWidget {
  const OneTimeCodeView({
    super.key,
    required this.controller,
    required this.settings,
  });

  final OneTimeCodeController controller;
  final AuthViewSettings settings;

  @override
  State<OneTimeCodeView> createState() => _OneTimeCodeViewState();
}

class _OneTimeCodeViewState extends State<OneTimeCodeView> {
  OneTimeCodeController get controller => widget.controller;

  OneTimeCodeStore get store => controller.store;

  AuthNavigator get navigator => widget.settings.navigator;

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> onVerify(OneTimeCodeChallengeEntity challenge) async {
    final user = await controller.verifyCode(challenge);

    if (!mounted || user == null) {
      return;
    }

    navigator.openDestination(
      context,
      controller.destinationSettings.destinationFor(user),
      user,
    );
  }

  Future<void> onResend(OneTimeCodeChallengeEntity challenge) async {
    final wasCodeSent = await controller.resendCode(challenge);

    if (!mounted) {
      return;
    }

    if (wasCodeSent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.settings.textsOf(context).codeSent)),
      );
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
            OneTimeCodeStoreInitialState() => OneTimeCodeRequestComponent(
              store: store,
              channel: controller.channel,
              texts: texts,
              onSubmit: controller.requestCode,
              onBackToSignIn: () => navigator.openSignIn(context),
            ),
            OneTimeCodeStoreSuccessState(:final challenge) =>
              OneTimeCodeEntryComponent(
                store: store,
                challenge: challenge,
                channel: controller.channel,
                texts: texts,
                onSubmit: () => onVerify(challenge),
                onResend: () => onResend(challenge),
                onChangeDestination: controller.changeDestination,
              ),
          };
        },
      ),
    );
  }
}
