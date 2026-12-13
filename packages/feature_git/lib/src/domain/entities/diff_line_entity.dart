import 'diff_line_kind_enum.dart';

class DiffLineEntity {
  const DiffLineEntity({
    required this.kind,
    required this.text,
  });

  final DiffLineKindEnum kind;
  final String text;
}
