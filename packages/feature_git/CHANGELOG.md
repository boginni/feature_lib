## 0.1.0

- `GitOperationsRepository` and `GitOperationsRepositoryImpl`: status, changes, unpushed commits, fetch, commit and push, on many repositories at once.
- `GitDatasource`: the same on one repository, plus `diffFiles` for two files anywhere.
- `GitDiffFormat`: reads any `git diff` output.
