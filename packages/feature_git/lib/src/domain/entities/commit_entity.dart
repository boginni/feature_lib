class CommitEntity {
  const CommitEntity({
    required this.hash,
    required this.subject,
    this.author = '',
    this.committedAt,
  });

  final String hash;
  final String subject;
  final String author;
  final DateTime? committedAt;
}
