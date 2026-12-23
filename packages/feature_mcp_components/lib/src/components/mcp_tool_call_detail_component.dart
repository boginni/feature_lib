import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_text_card.dart';

/// What an agent sent to a tool, and what the tool answered.
class McpToolCallDetailComponent extends StatelessWidget {
  const McpToolCallDetailComponent({
    super.key,
    required this.toolCall,
    required this.texts,
  });

  final McpToolCallEntity toolCall;

  final McpConnectionTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        ListTile(
          title: Text(
            toolCall.toolName,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          trailing: toolCall.isError
              ? Chip(
                  avatar: Icon(Icons.block, size: 16, color: colorScheme.error),
                  label: Text(texts.refused),
                )
              : null,
        ),
        McpTextCard(title: texts.arguments, text: toolCall.argumentsText),
        McpTextCard(title: texts.answer, text: toolCall.answerText),
      ],
    );
  }
}
