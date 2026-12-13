import 'package:flutter/material.dart';

import '../entities/choice_style_enum.dart';
import '../entities/setting_option_entity.dart';
import 'choice_menu_widget.dart';
import 'choice_segments_widget.dart';
import 'setting_tile_component.dart';

class ChoiceSettingTile<T> extends StatelessWidget {
  const ChoiceSettingTile({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.subtitle,
    this.error,
    this.icon,
    this.style = ChoiceStyleEnum.adaptive,
    this.maxSegments = 3,
  });

  final String title;
  final T value;
  final List<SettingOptionEntity<T>> options;

  /// Null disables it.
  final ValueChanged<T>? onChanged;

  /// The selected option's description takes its place when there is one.
  final String? subtitle;
  final String? error;
  final IconData? icon;
  final ChoiceStyleEnum style;
  final int maxSegments;

  bool get isSegmented => switch (style) {
    ChoiceStyleEnum.segmented => true,
    ChoiceStyleEnum.menu => false,
    ChoiceStyleEnum.adaptive => options.length <= maxSegments,
  };

  @override
  Widget build(BuildContext context) {
    final selected = options
        .where((option) => option.value == value)
        .firstOrNull;

    return SettingTileComponent(
      title: title,
      subtitle: selected?.description ?? subtitle,
      error: error,
      icon: icon,
      control: isSegmented
          ? ChoiceSegmentsWidget(
              options: options,
              selected: selected,
              onChanged: onChanged,
            )
          : ChoiceMenuWidget(
              options: options,
              selected: selected,
              onChanged: onChanged,
            ),
    );
  }
}
