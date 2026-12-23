import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_text_card.dart';

/// A tool as agents see it: its name, what it says it does, and the arguments it takes.
class McpToolDetailComponent extends StatelessWidget {
  const McpToolDetailComponent({
    super.key,
    required this.tool,
    required this.texts,
  });

  final McpToolInfoEntity tool;

  final McpConnectionTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        ListTile(
          title: Text(tool.name, style: Theme.of(context).textTheme.titleLarge),
        ),
        McpTextCard(title: texts.description, text: tool.description),
        McpTextCard(title: texts.arguments, text: tool.inputSchemaText),
      ],
    );
  }
}
