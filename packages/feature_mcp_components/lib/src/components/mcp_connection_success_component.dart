import 'package:flutter/material.dart';

import '../controllers/mcp_connection_controller.dart';
import '../controllers/mcp_connection_store.dart';
import '../controllers/mcp_connection_tab_enum.dart';
import '../entities/mcp_connection_texts_entity.dart';
import '../entities/mcp_shared_file_entity.dart';
import 'mcp_activity_component.dart';
import 'mcp_agent_texts_component.dart';
import 'mcp_connection_tabs_widget.dart';
import 'mcp_status_component.dart';
import 'mcp_tools_component.dart';

/// The tabs, and the one chosen.
class McpConnectionSuccessComponent extends StatelessWidget {
  const McpConnectionSuccessComponent({
    super.key,
    required this.state,
    required this.store,
    required this.controller,
    required this.texts,
    required this.sharedFiles,
  });

  final McpConnectionStoreSuccessState state;

  final McpConnectionStore store;

  final McpConnectionController controller;

  final McpConnectionTextsEntity texts;

  final List<McpSharedFileEntity> sharedFiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        McpConnectionTabsWidget(
          selectedTab: store.selectedTab,
          texts: texts,
          onSelectTab: controller.selectTab,
        ),
        Expanded(
          child: switch (store.selectedTab) {
            McpConnectionTabEnum.status => McpStatusComponent(
              connection: state.connection,
              runningSessionCount: state.runningSessionCount,
              sharedFiles: sharedFiles,
              texts: texts,
              runningCommand: store.runningCommand,
              commandOutput: store.commandOutput,
              hasCommandFailed: store.hasCommandFailed,
              onRunCommand: controller.runCommand,
            ),
            McpConnectionTabEnum.whatAgentsRead => McpAgentTextsComponent(
              state: state,
              store: store,
              texts: texts,
              controller: controller,
            ),
            McpConnectionTabEnum.tools => McpToolsComponent(
              description: state.description,
              hiddenToolNames: state.agentTexts.hiddenToolNames,
              selectedToolName: store.selectedToolName,
              texts: texts,
              onSelectTool: controller.selectTool,
              onToggleTool: controller.toggleTool,
            ),
            McpConnectionTabEnum.activity => McpActivityComponent(
              sessions: state.sessions,
              selectedToolCall: store.selectedToolCall,
              texts: texts,
              onSelectToolCall: controller.selectToolCall,
            ),
          },
        ),
      ],
    );
  }
}
