import 'package:flutter/material.dart';

import '../../domain/entities/auth_failure_reason_enum.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_legal_message_component.dart';

class AuthLegalDocumentFailureComponent extends StatelessWidget {
  const AuthLegalDocumentFailureComponent({
    super.key,
    required this.reason,
    required this.isDocumentMissing,
    required this.texts,
    required this.maxContentWidth,
    required this.onTryAgain,
    required this.onClose,
  });

  final AuthFailureReasonEnum reason;
  final bool isDocumentMissing;
  final AuthTextsEntity texts;
  final double maxContentWidth;
  final VoidCallback onTryAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    if (isDocumentMissing) {
      return AuthLegalMessageComponent(
        icon: Icons.link_off,
        title: texts.invalidLink,
        description: texts.thisLinkIsInvalidOrHasExpired,
        actionLabel: texts.continueToTheApp,
        onAction: onClose,
        maxContentWidth: maxContentWidth,
      );
    }

    return AuthLegalMessageComponent(
      icon: Icons.error_outline,
      title: texts.failure(reason),
      description: '',
      actionLabel: texts.tryAgain,
      onAction: onTryAgain,
      maxContentWidth: maxContentWidth,
    );
  }
}
