import 'package:flutter/material.dart';

import '../../domain/entities/sandbox_message_entity.dart';
import '../entities/sandbox_inbox_texts_entity.dart';
import 'sandbox_message_tile.dart';

class SandboxInboxMessagesComponent extends StatelessWidget {
  const SandboxInboxMessagesComponent({
    super.key,
    required this.messages,
    required this.texts,
    required this.onOpenLink,
  });

  final List<SandboxMessageEntity> messages;
  final SandboxInboxTextsEntity texts;
  final ValueChanged<SandboxMessageEntity> onOpenLink;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360, maxHeight: 320),
        child: messages.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Text(texts.noMessagesYet),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final message in messages)
                    SandboxMessageTile(
                      message: message,
                      texts: texts,
                      onOpenLink: onOpenLink,
                    ),
                ],
              ),
      ),
    );
  }
}
