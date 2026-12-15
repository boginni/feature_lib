import 'package:flutter/material.dart';

import '../../domain/entities/auth_legal_document_entity.dart';
import '../controllers/auth_legal_document_store.dart';
import '../entities/auth_legal_entity.dart';
import '../entities/auth_texts_entity.dart';
import 'auth_legal_markdown_component.dart';
import 'auth_legal_message_component.dart';

class AuthLegalDocumentSuccessComponent extends StatelessWidget {
  const AuthLegalDocumentSuccessComponent({
    super.key,
    required this.document,
    required this.display,
    required this.legal,
    required this.texts,
    required this.maxContentWidth,
    required this.maxDocumentWidth,
    required this.webPageBuilder,
    required this.onOpenLink,
    required this.onOpenAgain,
    required this.onClose,
  });

  final AuthLegalDocumentEntity document;
  final AuthLegalDocumentDisplayState display;
  final AuthLegalEntity? legal;
  final AuthTextsEntity texts;
  final double maxContentWidth;
  final double maxDocumentWidth;
  final Widget Function(BuildContext context, Uri uri)? webPageBuilder;
  final ValueChanged<String> onOpenLink;
  final ValueChanged<Uri> onOpenAgain;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return switch (display) {
      AuthLegalDocumentPlaceholderDisplayState() => AuthLegalMessageComponent(
        icon: Icons.description_outlined,
        title: document.title,
        description: legal?.thisDocumentIsNotAvailableYet ?? '',
        actionLabel: texts.continueToTheApp,
        onAction: onClose,
        maxContentWidth: maxContentWidth,
      ),
      AuthLegalDocumentMarkdownDisplayState(:final markdown) =>
        AuthLegalMarkdownComponent(
          markdown: markdown,
          maxContentWidth: maxDocumentWidth,
          onOpenLink: onOpenLink,
        ),
      AuthLegalDocumentWebPageDisplayState(:final uri) =>
        webPageBuilder?.call(context, uri) ?? const SizedBox.shrink(),
      AuthLegalDocumentOpenedInBrowserDisplayState(:final uri) =>
        AuthLegalMessageComponent(
          icon: Icons.open_in_new,
          title: document.title,
          description: legal?.itOpenedInYourBrowser ?? '',
          actionLabel: legal?.openAgain ?? '',
          onAction: () => onOpenAgain(uri),
          maxContentWidth: maxContentWidth,
        ),
    };
  }
}
