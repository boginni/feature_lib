import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';

import '../entities/account_settings_texts_entity.dart';

class AccountUserTile extends StatelessWidget {
  const AccountUserTile({super.key, required this.user, required this.texts});

  final AuthUserEntity user;
  final AccountSettingsTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    final knownNames = [
      user.displayName,
      user.email,
      user.phoneNumber,
    ].where((name) => name.isNotEmpty).toList();
    final fallbackName = user.isGuest ? texts.guest : texts.account;
    final title = knownNames.firstOrNull ?? fallbackName;
    final subtitle = knownNames.elementAtOrNull(1);
    final hasPhoto = user.photoUrl.isNotEmpty;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        foregroundImage: hasPhoto ? NetworkImage(user.photoUrl) : null,
        onForegroundImageError: hasPhoto ? (error, stackTrace) {} : null,
        child: knownNames.isEmpty
            ? const Icon(Icons.person_outline)
            : Text(title.characters.first.toUpperCase()),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
    );
  }
}
