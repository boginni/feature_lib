import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

class CommitTile extends StatelessWidget {
  const CommitTile({
    super.key,
    required this.commit,
  });

  final CommitEntity commit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Text(
        commit.hash,
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          color: theme.colorScheme.outline,
        ),
      ),
      title: Text(commit.subject),
      trailing: Text(commit.author, style: theme.textTheme.labelSmall),
    );
  }
}
