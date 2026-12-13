import 'package:flutter/material.dart';

import '../entities/commit_option_entity.dart';

class CommitMenuButton extends StatelessWidget {
  const CommitMenuButton({
    super.key,
    required this.tooltip,
    required this.options,
    this.isEnabled = true,
  });

  final String tooltip;
  final List<CommitOptionEntity> options;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<CommitOptionEntity>(
      tooltip: tooltip,
      enabled: isEnabled,
      icon: const Icon(Icons.check_circle_outline),
      onSelected: (option) => option.onSelected(),
      itemBuilder: (context) {
        return [
          for (final option in options)
            PopupMenuItem(
              value: option,
              child: ListTile(
                leading: Icon(option.icon),
                title: Text(option.title),
                subtitle: Text(option.description),
              ),
            ),
        ];
      },
    );
  }
}
