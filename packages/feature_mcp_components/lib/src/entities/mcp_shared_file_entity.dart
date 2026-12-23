/// A file the app's tools read or change, listed on the status tab with what it is.
class McpSharedFileEntity {
  const McpSharedFileEntity({required this.label, required this.path});

  final String label;

  final String path;
}
