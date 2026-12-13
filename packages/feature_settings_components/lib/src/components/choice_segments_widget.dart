import 'package:flutter/material.dart';

import '../entities/setting_option_entity.dart';

class ChoiceSegmentsWidget<T> extends StatelessWidget {
  const ChoiceSegmentsWidget({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<SettingOptionEntity<T>> options;
  final SettingOptionEntity<T>? selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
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
}
