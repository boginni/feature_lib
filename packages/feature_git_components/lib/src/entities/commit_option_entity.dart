import 'package:flutter/widgets.dart';

class CommitOptionEntity {
  const CommitOptionEntity({
    required this.icon,
    required this.title,
    required this.description,
    required this.onSelected,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onSelected;
}
