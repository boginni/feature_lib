import '../domain/entities/commit_entity.dart';

class GitLogFormat {
  const GitLogFormat();

  static const format = '%h%x1f%an%x1f%cI%x1f%s';

  List<CommitEntity> parse(String output) {
    final commits = <CommitEntity>[];

    for (final line in output.split('\n')) {
      if (line.split('\x1f') case [
        final hash,
        final author,
        final committedAt,
        final subject,
      ]) {
        commits.add(
          CommitEntity(
            hash: hash,
            subject: subject,
            author: author,
            committedAt: DateTime.tryParse(committedAt),
          ),
        );
      }
    }

    return commits;
  }
}
