import 'package:flutter/material.dart';

import '../../domain/entities/sandbox_message_entity.dart';
import '../../domain/entities/sandbox_message_kind_enum.dart';
import '../entities/sandbox_inbox_texts_entity.dart';

class SandboxMessageTile extends StatelessWidget {
  const SandboxMessageTile({
    super.key,
    required this.message,
    required this.texts,
    required this.onOpenLink,
  });

  final SandboxMessageEntity message;
  final SandboxInboxTextsEntity texts;
  final ValueChanged<SandboxMessageEntity> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final isOneTimeCode = message.kind == SandboxMessageKindEnum.oneTimeCode;

    return ListTile(
      title: Text(texts.messageKind(message.kind)),
      subtitle: Text(message.destination),
      trailing: isOneTimeCode
          ? Text(message.code)
          : const Icon(Icons.open_in_new),
      onTap: isOneTimeCode ? null : () => onOpenLink(message),
    );
  }
}
