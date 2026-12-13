import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';
import 'git_fact_widget.dart';

class WorkingTreeFactsWidget extends StatelessWidget {
  const WorkingTreeFactsWidget({
    super.key,
    required this.workingTree,
    required this.texts,
  });

  final WorkingTreeEntity workingTree;
  final GitTextsEntity texts;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final changedFiles = workingTree.files.length;

    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        GitFactWidget(
          icon: Icons.commit,
          text: workingTree.branch,
          tooltip: workingTree.branch,
        ),
        if (changedFiles > 0)
          GitFactWidget(
            icon: Icons.edit_note,
            text: texts.xChanged(changedFiles),
            tooltip: texts.xChanged(changedFiles),
            color: colorScheme.tertiary,
          ),
        if (workingTree.ahead > 0)
          GitFactWidget(
            icon: Icons.arrow_upward,
            text: '${workingTree.ahead}',
            tooltip: texts.xCommitsToPush(workingTree.ahead),
          ),
        if (workingTree.behind > 0)
          GitFactWidget(
            icon: Icons.arrow_downward,
            text: '${workingTree.behind}',
            tooltip: texts.xCommitsBehind(workingTree.behind),
            color: colorScheme.error,
          ),
      ],
    );
  }
}
