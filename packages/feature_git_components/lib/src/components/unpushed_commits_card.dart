import 'package:feature_git/feature_git.dart';
import 'package:flutter/material.dart';

import '../entities/git_texts_entity.dart';
import 'commit_tile.dart';

class UnpushedCommitsCard extends StatelessWidget {
  const UnpushedCommitsCard({
    super.key,
    required this.unpushed,
    required this.isIncluded,
    required this.isEnabled,
    required this.texts,
    required this.onToggle,
  });

  final UnpushedCommitsEntity unpushed;
  final bool isIncluded;
  final bool isEnabled;
  final GitTextsEntity texts;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final workingTree = unpushed.workingTree;
    final behind = workingTree?.behind ?? 0;
    final canPush = unpushed.canPush;
    final willPublishBranch = canPush && unpushed.publishesBranch;
    final remoteToPublishTo = willPublishBranch ? unpushed.remoteName : null;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CheckboxListTile(
            value: canPush && isIncluded,
            onChanged: canPush && isEnabled ? (_) => onToggle() : null,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              [unpushed.repository.name, ?workingTree?.branch].join(' · '),
            ),
            subtitle: Text(
              [
                if (unpushed.isGitRepository == false)
                  texts.notAGitRepository
                else if (unpushed.isDetached)
                  texts.notOnABranch
                else if (unpushed.hasRemote == false)
                  texts.noRemoteToPushTo
                else if (canPush == false)
                  texts.nothingToPush
                else
                  texts.xCommitsToPush(unpushed.commitCount),
                if (behind > 0) texts.xCommitsBehind(behind),
                if (remoteToPublishTo != null)
                  texts.publishesThisBranchToX(remoteToPublishTo),
              ].join(' · '),
            ),
          ),
          if (canPush) ...[
            for (final commit in unpushed.commits) CommitTile(commit: commit),
            if (unpushed.hiddenCommitCount > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Text(texts.xMoreCommits(unpushed.hiddenCommitCount)),
              ),
          ],
        ],
      ),
    );
  }
}
