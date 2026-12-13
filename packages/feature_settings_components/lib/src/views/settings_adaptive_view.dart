import 'package:flutter/material.dart';

import '../entities/settings_section_entity.dart';
import 'settings_list_view.dart';
import 'settings_split_view.dart';

/// The sections at the side when there is room, one list when there isn't.
class SettingsAdaptiveView extends StatelessWidget {
  const SettingsAdaptiveView({
    super.key,
    required this.sections,
    required this.selectedId,
    required this.onSelect,
    this.splitMinWidth = 840,
    this.maxContentWidth = 720,
  });

  final List<SettingsSectionEntity> sections;
  final String? selectedId;
  final ValueSetter<String> onSelect;
  final double splitMinWidth;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasRoom = constraints.maxWidth >= splitMinWidth;

        if (hasRoom && sections.length > 1) {
          return SettingsSplitView(
            sections: sections,
            selectedId: selectedId,
            onSelect: onSelect,
            maxContentWidth: maxContentWidth,
          );
        }

        return SettingsListView(
          sections: sections,
          maxContentWidth: maxContentWidth,
        );
      },
    );
  }
}
