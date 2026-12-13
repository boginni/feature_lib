class GitTextsEntity {
  const GitTextsEntity({
    required this.fetch,
    required this.commit,
    required this.push,
    required this.refresh,
    required this.tryAgain,
    required this.cancel,
    required this.close,
    required this.clearSelection,
    required this.selectAll,
    required this.noRepositories,
    required this.notAGitRepository,
    required this.reviewAndCommit,
    required this.seeEachDiffAndWriteMessages,
    required this.oneMessageForAll,
    required this.commitsEverythingInEachRepository,
    required this.commitMessage,
    required this.messageCannotBeEmpty,
    required this.leaveEmptyToSkipThisRepository,
    required this.commitRepositoriesWithAMessage,
    required this.nothingToCommit,
    required this.reviewAndPush,
    required this.nothingToPush,
    required this.noRemoteToPushTo,
    required this.notOnABranch,
    required this.xSelected,
    required this.xChanged,
    required this.xCommitsToPush,
    required this.xCommitsBehind,
    required this.xMoreCommits,
    required this.xOfYSucceeded,
    required this.commitsAllChangesInX,
    required this.publishesThisBranchToX,
    required this.pushXRepositories,
  });

  final String fetch;
  final String commit;
  final String push;
  final String refresh;
  final String tryAgain;
  final String cancel;
  final String close;
  final String clearSelection;
  final String selectAll;
  final String noRepositories;
  final String notAGitRepository;
  final String reviewAndCommit;
  final String seeEachDiffAndWriteMessages;
  final String oneMessageForAll;
  final String commitsEverythingInEachRepository;
  final String commitMessage;
  final String messageCannotBeEmpty;
  final String leaveEmptyToSkipThisRepository;
  final String commitRepositoriesWithAMessage;
  final String nothingToCommit;
  final String reviewAndPush;
  final String nothingToPush;
  final String noRemoteToPushTo;
  final String notOnABranch;
  final String Function(int count) xSelected;
  final String Function(int count) xChanged;
  final String Function(int count) xCommitsToPush;
  final String Function(int count) xCommitsBehind;
  final String Function(int count) xMoreCommits;
  final String Function(int succeeded, int total) xOfYSucceeded;
  final String Function(String repositoryNames) commitsAllChangesInX;
  final String Function(String remoteName) publishesThisBranchToX;
  final String Function(int count) pushXRepositories;
}
