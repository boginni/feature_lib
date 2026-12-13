import 'working_tree_file_entity.dart';

class WorkingTreeEntity {
  const WorkingTreeEntity({
    required this.branch,
    this.hasUpstream = false,
    this.isDetached = false,
    this.ahead = 0,
    this.behind = 0,
    this.files = const [],
  });

  final String branch;
  final bool hasUpstream;
  final bool isDetached;
  final int ahead;
  final int behind;
  final List<WorkingTreeFileEntity> files;

  bool get isClean => files.isEmpty && ahead == 0;
}
