import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';
import '../entities/mcp_shared_file_entity.dart';
import 'mcp_claude_code_card.dart';
import 'mcp_files_card.dart';
import 'mcp_program_card.dart';
import 'mcp_status_card.dart';
import 'mcp_text_card.dart';

/// Whether agents can start the MCP server, the commands that make it so, and the files it uses.
class McpStatusComponent extends StatelessWidget {
  const McpStatusComponent({
    super.key,
    required this.connection,
    required this.runningSessionCount,
    required this.sharedFiles,
    required this.texts,
    required this.runningCommand,
    required this.commandOutput,
    required this.hasCommandFailed,
    required this.onRunCommand,
  });

  final McpConnectionEntity connection;

  final int runningSessionCount;

  final List<McpSharedFileEntity> sharedFiles;

  final McpConnectionTextsEntity texts;

  final McpCommandEnum? runningCommand;

  final String commandOutput;

  final bool hasCommandFailed;

  final ValueChanged<McpCommandEnum> onRunCommand;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        McpProgramCard(
          connection: connection,
          texts: texts,
          runningCommand: runningCommand,
          onRunCommand: onRunCommand,
        ),
        McpClaudeCodeCard(
          connection: connection,
          texts: texts,
          runningCommand: runningCommand,
          onRunCommand: onRunCommand,
        ),
        if (commandOutput.isNotEmpty)
          McpTextCard(
            title: hasCommandFailed
                ? texts.theCommandFailed
                : texts.commandOutput,
            text: commandOutput,
          ),
        McpStatusCard(
          icon: Icons.cable,
          title: texts.connection,
          isReady: runningSessionCount > 0,
          isProblemWhenNotReady: false,
          statusText: texts.sessionsRunningNowX(runningSessionCount),
          children: [
            ListTile(
              title: Text(texts.standardInputAndOutputNoPort),
              subtitle: Text(texts.eachAgentSessionStartsItsOwnCopyMessage),
            ),
          ],
        ),
        McpFilesCard(
          connection: connection,
          sharedFiles: sharedFiles,
          texts: texts,
        ),
      ],
    );
  }
}
