import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_session_tiles_widget.dart';
import 'mcp_tool_call_detail_component.dart';

/// Each time an agent started the MCP server, the tools it called, and the chosen call in full.
class McpActivityComponent extends StatelessWidget {
  const McpActivityComponent({
    super.key,
    required this.sessions,
    required this.selectedToolCall,
    required this.texts,
    required this.onSelectToolCall,
  });

  /// Newest first.
  final List<McpSessionEntity> sessions;

  final McpToolCallEntity? selectedToolCall;

  final McpConnectionTextsEntity texts;

  final ValueChanged<McpToolCallEntity> onSelectToolCall;

  @override
  Widget build(BuildContext context) {
    final selectedToolCall = this.selectedToolCall;

    if (sessions.isEmpty) {
      return Center(child: Text(texts.noAgentHasConnectedYet));
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 340,
          child: ListView(
            children: [
              for (final session in sessions)
                McpSessionTilesWidget(
                  session: session,
                  selectedToolCall: selectedToolCall,
                  texts: texts,
                  onSelectToolCall: onSelectToolCall,
                ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: selectedToolCall == null
              ? Center(child: Text(texts.chooseAToolCallMessage))
              : McpToolCallDetailComponent(
                  toolCall: selectedToolCall,
                  texts: texts,
                ),
        ),
      ],
    );
  }
}
