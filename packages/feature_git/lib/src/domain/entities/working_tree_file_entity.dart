class WorkingTreeFileEntity {
  const WorkingTreeFileEntity({
    required this.path,
    required this.status,
  });

  final String path;
  final String status;

  bool get isUntracked => status == '??';
}
