import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A label over a path or a command, which can be selected or copied, with an optional action beside it.
class McpCommandTile extends StatelessWidget {
  const McpCommandTile({
    super.key,
    required this.label,
    required this.text,
    required this.copyTooltip,
    this.action,
  });

  final String label;

  final String text;

  final String copyTooltip;

  /// A button that runs [text] for the user.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final action = this.action;

    return ListTile(
      title: Text(label),
      subtitle: SelectableText(
        text,
        style: textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          IconButton(
            tooltip: copyTooltip,
            icon: const Icon(Icons.copy_outlined),
            onPressed: () => Clipboard.setData(ClipboardData(text: text)),
          ),
          ?action,
        ],
      ),
    );
  }
}
