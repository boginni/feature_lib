import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

class AccountLegalComponent extends StatelessWidget {
  const AccountLegalComponent({
    super.key,
    required this.legal,
    required this.onOpenDocument,
  });

  final AuthLegalEntity legal;
  final ValueChanged<AuthLegalDocumentEntity> onOpenDocument;

  @override
  Widget build(BuildContext context) {
    return SettingsGroupComponent(
      children: [
        for (final document in legal.documents)
          ActionSettingTile(
            title: document.title,
            icon: Icons.description_outlined,
            trailingIcon: document.content is AuthLegalExternalUrlContentEntity
                ? Icons.open_in_new
                : Icons.chevron_right,
            onTap: () => onOpenDocument(document),
          ),
      ],
    );
  }
}
