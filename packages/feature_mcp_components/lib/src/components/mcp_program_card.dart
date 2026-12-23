import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_command_button.dart';
import 'mcp_command_tile.dart';
import 'mcp_status_card.dart';

/// Whether the program agents start is built, where it is, and building it.
class McpProgramCard extends StatelessWidget {
  const McpProgramCard({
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
    final isBuilt = connection.isProgramBuilt;

    return McpStatusCard(
      icon: Icons.terminal,
      title: texts.program,
      isReady: isBuilt,
      statusText: isBuilt ? texts.built : texts.notBuilt,
      children: [
        McpCommandTile(
          label: texts.path,
          text: connection.programPath,
          copyTooltip: texts.copy,
        ),
        McpCommandTile(
          label: isBuilt
              ? texts.buildItAgainAfterChangesWith
              : texts.buildItWith,
          text: connection.buildCommand,
          copyTooltip: texts.copy,
          action: McpCommandButton(
            command: McpCommandEnum.build,
            label: texts.build,
            runningCommand: runningCommand,
            onRun: onRunCommand,
          ),
        ),
      ],
    );
  }
}
