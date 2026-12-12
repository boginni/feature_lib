import 'package:flutter/material.dart';

import '../entities/settings_section_entity.dart';
import 'settings_list_layout.dart';

class SettingsSplitLayout extends StatelessWidget {
  const SettingsSplitLayout({
    super.key,
    required this.sections,
    required this.selectedId,
    required this.onSelect,
    this.header,
    this.navigationWidth = 240,
    this.maxContentWidth = 720,
  });

  final List<SettingsSectionEntity> sections;

  // The first section when null or unknown.
  final String? selectedId;
  final ValueSetter<String> onSelect;

  // Above the sections' names.
  final Widget? header;
  final double navigationWidth;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final selected = sections
        .where((section) => section.id == selectedId)
        .followedBy(sections)
        .first;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: navigationWidth,
          child: Material(
            type: MaterialType.transparency,
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                ?header,
                for (final section in sections)
                  ListTile(
                    leading: section.icon == null ? null : Icon(section.icon),
                    title: Text(section.title),
                    selected: section.id == selected.id,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onTap: () => onSelect(section.id),
                  ),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: SettingsListLayout(
            // Each section scrolls on its own, and is found where it was left.
            key: PageStorageKey('settings_section_${selected.id}'),
            sections: [selected],
            maxContentWidth: maxContentWidth,
          ),
        ),
      ],
    );
  }
}
