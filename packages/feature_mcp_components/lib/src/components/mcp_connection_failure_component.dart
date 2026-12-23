import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';

class McpConnectionFailureComponent extends StatelessWidget {
  const McpConnectionFailureComponent({
    super.key,
    required this.texts,
    required this.onRetry,
  });

  final McpConnectionTextsEntity texts;

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(texts.couldNotLoadTheAgentConnection),
          OutlinedButton(onPressed: onRetry, child: Text(texts.tryAgain)),
        ],
      ),
    );
  }
}
