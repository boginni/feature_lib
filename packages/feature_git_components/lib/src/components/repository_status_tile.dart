import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';
import 'working_tree_facts_widget.dart';

class RepositoryStatusTile extends StatelessWidget {
  const RepositoryStatusTile({
    super.key,
    required this.status,
    required this.isSelected,
    required this.texts,
    required this.onToggle,
  });

  final RepositoryStatusEntity status;
  final bool isSelected;
  final GitTextsEntity texts;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: isSelected,
      onChanged: (_) => onToggle(),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(status.repository.name),
      subtitle: switch (status.workingTree) {
        final workingTree? => WorkingTreeFactsWidget(
          workingTree: workingTree,
          texts: texts,
        ),
        null => Text(
          texts.notAGitRepository,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      },
    );
  }
}
