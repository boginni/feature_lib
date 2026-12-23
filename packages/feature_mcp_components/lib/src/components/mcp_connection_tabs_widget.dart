import 'package:flutter/material.dart';

import '../controllers/mcp_connection_tab_enum.dart';
import '../entities/mcp_connection_texts_entity.dart';

/// The four tabs of the MCP page.
class McpConnectionTabsWidget extends StatelessWidget {
  const McpConnectionTabsWidget({
    super.key,
    required this.selectedTab,
    required this.texts,
    required this.onSelectTab,
  });

  final McpConnectionTabEnum selectedTab;

  final McpConnectionTextsEntity texts;

  final ValueChanged<McpConnectionTabEnum> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SegmentedButton<McpConnectionTabEnum>(
        showSelectedIcon: false,
        selected: {selectedTab},
        onSelectionChanged: (tabs) => onSelectTab(tabs.single),
        segments: [
          ButtonSegment(
            value: McpConnectionTabEnum.status,
            icon: const Icon(Icons.power_settings_new),
            label: Text(texts.status),
          ),
          ButtonSegment(
            value: McpConnectionTabEnum.whatAgentsRead,
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(texts.whatAgentsRead),
          ),
          ButtonSegment(
            value: McpConnectionTabEnum.tools,
            icon: const Icon(Icons.build_outlined),
            label: Text(texts.tools),
          ),
          ButtonSegment(
            value: McpConnectionTabEnum.activity,
            icon: const Icon(Icons.history),
            label: Text(texts.activity),
          ),
        ],
      ),
    );
  }
}
