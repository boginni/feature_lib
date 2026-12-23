import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';

/// A session's header (client, when, running or ended) and a tile per tool it called.
class McpSessionTilesWidget extends StatelessWidget {
  const McpSessionTilesWidget({
    super.key,
    required this.session,
    required this.selectedToolCall,
    required this.texts,
    required this.onSelectToolCall,
  });

  final McpSessionEntity session;

  final McpToolCallEntity? selectedToolCall;

  final McpConnectionTextsEntity texts;

  final ValueChanged<McpToolCallEntity> onSelectToolCall;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final startedAt = session.startedAt;
    final startedAtText =
        '${localizations.formatShortDate(startedAt)} '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(startedAt))}';
    final clientName = session.clientName.isEmpty
        ? texts.unknownClient
        : session.clientName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(
            Icons.circle,
            size: 12,
            color: session.isRunning
                ? Colors.green
                : colorScheme.onSurfaceVariant,
          ),
          title: Text(clientName),
          subtitle: Text(
            '$startedAtText · '
            '${session.isRunning ? texts.runningNow : texts.ended} · '
            '${texts.xToolCalls(session.toolCalls.length)}',
          ),
        ),

        for (final toolCall in session.toolCalls)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.only(left: 48, right: 16),
            selected: identical(toolCall, selectedToolCall),
            leading: Icon(
              toolCall.isError ? Icons.block : Icons.build_outlined,
              size: 18,
              color: toolCall.isError ? colorScheme.error : null,
            ),
            title: Text(toolCall.toolName),
            trailing: Text(
              localizations.formatTimeOfDay(
                TimeOfDay.fromDateTime(toolCall.calledAt),
              ),
            ),
            onTap: () => onSelectToolCall(toolCall),
          ),

        const Divider(),
      ],
    );
  }
}
