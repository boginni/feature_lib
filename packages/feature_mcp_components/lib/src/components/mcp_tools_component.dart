import 'package:flutter/material.dart';

import '../controllers/mcp_description_state.dart';
import '../entities/mcp_connection_texts_entity.dart';
import 'mcp_description_unavailable_component.dart';
import 'mcp_tool_detail_component.dart';
import 'mcp_tool_tile.dart';

/// Each tool, whether agents are offered it, and the chosen one's description and arguments.
class McpToolsComponent extends StatelessWidget {
  const McpToolsComponent({
    super.key,
    required this.description,
    required this.hiddenToolNames,
    required this.selectedToolName,
    required this.texts,
    required this.onSelectTool,
    required this.onToggleTool,
  });

  final McpDescriptionState description;

  final Set<String> hiddenToolNames;

  /// Empty chooses the first.
  final String selectedToolName;

  final McpConnectionTextsEntity texts;

  final ValueChanged<String> onSelectTool;

  final ValueChanged<String> onToggleTool;

  @override
  Widget build(BuildContext context) {
    final description = this.description;

    if (description is McpDescriptionUnavailableState) {
      return McpDescriptionUnavailableComponent(
        failure: description.failure,
        texts: texts,
      );
    }

    final tools =
        (description as McpDescriptionAvailableState).description.tools;
    final selectedTool =
        tools.where((tool) => tool.name == selectedToolName).firstOrNull ??
        tools.firstOrNull;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 320,
          child: ListView(
            children: [
              for (final tool in tools)
                McpToolTile(
                  tool: tool,
                  isSelected: tool == selectedTool,
                  isHidden: hiddenToolNames.contains(tool.name),
                  texts: texts,
                  onSelect: onSelectTool,
                  onToggle: onToggleTool,
                ),
            ],
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: selectedTool == null
              ? const Offstage()
              : McpToolDetailComponent(tool: selectedTool, texts: texts),
        ),
      ],
    );
  }
}
