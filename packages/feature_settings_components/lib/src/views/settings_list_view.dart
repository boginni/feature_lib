import 'package:flutter/material.dart';

import '../entities/settings_section_entity.dart';

class SettingsListView extends StatelessWidget {
  const SettingsListView({
    super.key,
    required this.sections,
    this.showsTitles = true,
    this.maxContentWidth = 720,
    this.padding = const EdgeInsets.all(16),
    this.scrollController,
  });

  final List<SettingsSectionEntity> sections;
  final bool showsTitles;
  final double maxContentWidth;
  final EdgeInsets padding;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleLarge;
    final items = [
      for (final section in sections) ...[
        if (showsTitles) Text(section.title, style: titleStyle),
        ...section.children,
      ],
    ];

    return ListView.separated(
      controller: scrollController,
      padding: padding,
      itemCount: items.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 16);
      },
      itemBuilder: (context, index) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxContentWidth),
            child: SizedBox(width: double.infinity, child: items[index]),
          ),
        );
      },
    );
  }
}
