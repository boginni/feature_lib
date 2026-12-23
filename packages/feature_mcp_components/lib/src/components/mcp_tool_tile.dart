import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

import '../entities/mcp_connection_texts_entity.dart';

/// A tool in the list, chosen to see it, with a switch that offers it to agents or hides it.
class McpToolTile extends StatelessWidget {
  const McpToolTile({
    super.key,
    required this.tool,
    required this.isSelected,
    required this.isHidden,
    required this.texts,
    required this.onSelect,
    required this.onToggle,
  });

  final McpToolInfoEntity tool;

  final bool isSelected;

  final bool isHidden;

  final McpConnectionTextsEntity texts;

  final ValueChanged<String> onSelect;

  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: isSelected,
      leading: Icon(
        isHidden ? Icons.visibility_off_outlined : Icons.build_outlined,
      ),
      title: Text(tool.name),
      subtitle: Text(isHidden ? texts.hiddenFromAgents : texts.offeredToAgents),
      trailing: Switch(
        value: isHidden == false,
        onChanged: (isOffered) => onToggle(tool.name),
      ),
      onTap: () => onSelect(tool.name),
    );
  }
}
