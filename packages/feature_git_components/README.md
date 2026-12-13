# feature_git_components

Fetch, commit and push many git repositories at once, over `feature_git`. Take the ready
page, only the dialogs, or single widgets inside a page of your own.

Nothing here is translated: every text arrives in a `GitTextsEntity`. The colors follow `ThemeData`.

## The ready page

A list to select from, with fetch, commit and push for the selection:

```dart
GitRepositoriesView(
  texts: texts,
  controller: GitRepositoriesController(
    repository,
    repositories: repositories,
    store: store,
    commitReviewController: CommitReviewController(repository, store: commitReviewStore),
    quickCommitController: QuickCommitController(repository, store: quickCommitStore),
    pushReviewController: PushReviewController(repository, store: pushReviewStore),
  ),
)
```

It has no `Scaffold`, so it also fits a tab or a panel. `extraCommitOptions` adds ways to
commit to its menu, and `trailingActions` adds buttons to its bar. The stores are yours to
keep and dispose: while they live, the page comes back as it was left.

## Your own page

Show the repositories your way, and open only what you need:

```dart
unawaited(pushReviewController.start(selectedRepositories));
await context.showPushReview(pushReviewController, texts: texts);
```

`showCommitReview` and `showQuickCommit` work the same way. `CommitReviewComponent` and
`PushReviewComponent` are the dialogs' contents, for a page or a panel instead.

| Widget | Shows |
| --- | --- |
| `GitBulkActionsBar` | How many are selected, with fetch, commit, push and your own actions |
| `CommitMenuButton` | The ways to commit |
| `GitResultsBannerWidget`, `GitActionResultTile` | What git answered, for all or for one |
| `RepositoryListComponent`, `RepositoryStatusTile` | Repositories to select, with their state |
| `WorkingTreeFactsWidget` | Branch, changed files, commits ahead and behind |
| `RepositoryChangesCard` | One repository's diffs and its commit message |
| `UnpushedCommitsCard`, `CommitTile` | What a push would send |
| `FileDiffTile`, `DiffLinesWidget` | One file's diff |

These take values and callbacks, so they work with any state management. `project_tracker`
(`lib/src/ui/projects`) is a custom page made of them.
