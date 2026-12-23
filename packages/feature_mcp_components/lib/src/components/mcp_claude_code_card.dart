import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_command_button.dart';
import 'mcp_command_tile.dart';
import 'mcp_status_card.dart';

/// Whether Claude Code starts the program for every project, and registering or removing it.
class McpClaudeCodeCard extends StatelessWidget {
  const McpClaudeCodeCard({
    super.key,
    required this.connection,
    required this.texts,
    required this.runningCommand,
    required this.onRunCommand,
  });

  final McpConnectionEntity connection;

  final McpConnectionTextsEntity texts;

  final McpCommandEnum? runningCommand;

  final ValueChanged<McpCommandEnum> onRunCommand;

  @override
  Widget build(BuildContext context) {
    final isRegistered = connection.isRegisteredInClaudeCode;

    return McpStatusCard(
      icon: Icons.smart_toy_outlined,
      title: texts.claudeCode,
      isReady: isRegistered,
      statusText: isRegistered
          ? texts.registeredForEveryProject
          : texts.notRegistered,
      children: [
        McpCommandTile(
          label: isRegistered
              ? texts.xStarts(connection.serverName)
              : texts.registerItWith,
          text: isRegistered
              ? connection.registeredCommand
              : connection.registerCommand,
          copyTooltip: texts.copy,
          action: McpCommandButton(
            command: isRegistered
                ? McpCommandEnum.unregister
                : McpCommandEnum.register,
            label: isRegistered ? texts.unregister : texts.register,
            runningCommand: runningCommand,
            onRun: onRunCommand,
          ),
        ),
      ],
    );
  }
}
