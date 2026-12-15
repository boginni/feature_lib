import 'package:flutter/material.dart';

import '../../domain/entities/auth_legal_document_entity.dart';
import '../entities/auth_legal_entity.dart';

class AuthLegalNoticeComponent extends StatelessWidget {
  const AuthLegalNoticeComponent({
    super.key,
    required this.legal,
    required this.onOpenDocument,
  });

  final AuthLegalEntity legal;
  final ValueChanged<AuthLegalDocumentEntity> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          legal.agreementNotice,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            for (final document in legal.documents)
              TextButton(
                onPressed: () => onOpenDocument(document),
                child: Text(document.title),
              ),
          ],
        ),
      ],
    );
  }
}
