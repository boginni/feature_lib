import 'package:feature_mcp/feature_mcp.dart';
import 'package:flutter/material.dart';

/// Runs one command for the user, with a spinner while it runs; every command waits while one runs.
class McpCommandButton extends StatelessWidget {
  const McpCommandButton({
    super.key,
    required this.command,
    required this.label,
    required this.runningCommand,
    required this.onRun,
  });

  final McpCommandEnum command;

  final String label;

  final McpCommandEnum? runningCommand;

  final ValueChanged<McpCommandEnum> onRun;

  @override
  Widget build(BuildContext context) {
    final isRunning = runningCommand == command;
    final isAnyRunning = runningCommand != null;

    return FilledButton.tonalIcon(
      onPressed: isAnyRunning ? null : () => onRun(command),
      icon: isRunning
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.play_arrow),
      label: Text(label),
    );
  }
}
