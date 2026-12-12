import 'package:flutter/material.dart';

import '../entities/choice_style_enum.dart';
import '../entities/setting_option_entity.dart';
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

  // Null disables it.
  final ValueChanged<T>? onChanged;

  // The selected option's description takes its place when there is one.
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
      control: isSegmented ? _segments(selected) : _menu(selected),
    );
  }

  Widget _segments(SettingOptionEntity<T>? selected) {
    final onChanged = this.onChanged;

    return SegmentedButton<SettingOptionEntity<T>>(
      showSelectedIcon: false,
      emptySelectionAllowed: selected == null,
      segments: [
        for (final option in options)
          ButtonSegment(
            value: option,
            icon: option.icon == null ? null : Icon(option.icon),
            label: Text(option.label),
          ),
      ],
      selected: {?selected},
      onSelectionChanged: onChanged == null
          ? null
          : (selection) => onChanged(selection.single.value),
    );
  }

  Widget _menu(SettingOptionEntity<T>? selected) {
    final onChanged = this.onChanged;

    return DropdownButton<SettingOptionEntity<T>>(
      value: selected,
      underline: const SizedBox.shrink(),
      focusColor: Colors.transparent,
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (option.icon != null) Icon(option.icon),
                Text(option.label),
              ],
            ),
          ),
      ],
      onChanged: onChanged == null
          ? null
          : (option) {
              if (option != null) {
                onChanged(option.value);
              }
            },
    );
  }
}
