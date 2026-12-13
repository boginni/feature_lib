# feature_git

Git on one repository or many at once, through the `git` command: status, diffs, fetch,
commit and push. Pure Dart, without Flutter, so a command-line tool or a server can use it
too. `feature_git_components` has the widgets and a ready page.

It needs `git` installed and processes allowed: desktop and servers, not mobile or the web.

```dart
const git = GitDatasource();
const GitOperationsRepository repository = GitOperationsRepositoryImpl(
  git,
  RepositoriesDatasource(git),
);

const repositories = [
  GitRepositoryEntity(name: 'app', path: '/code/app'),
  GitRepositoryEntity(name: 'lib', path: '/code/lib'),
];

final result = await repository.push(repositories);
```

| Method | Does |
| --- | --- |
| `getStatuses` | Branch, changed files, commits ahead and behind |
| `getChanges` | The same, with each file's diff |
| `getUnpushedCommits` | What a push would send, and where |
| `fetch` | `fetch --all --prune`, all at the same time |
| `commitAll` | Commits everything in each repository, with its own message; an empty one skips it |
| `push` | Pushes each current branch, all at the same time |

- An action answers with one `GitActionResultEntity` per repository: one that fails says why
  and doesn't stop the others.
- `push` is never forced, so git refuses a branch that is behind its remote. A branch without
  an upstream is published to `origin` (or the first remote) and follows it from then on.
- Nothing waits for a password on a terminal: without saved credentials, git fails.
- Reading runs in an isolate. `GitDatasource` alone doesn't: use it inside an isolate of your own.
