import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

class GitActionResultTile extends StatelessWidget {
  const GitActionResultTile({
    super.key,
    required this.result,
  });

  final GitActionResultEntity result;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: result.isSuccess
          ? const Icon(Icons.check)
          : Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
      title: Text(result.repository.name),
      subtitle: SelectableText(result.output),
    );
  }
}
