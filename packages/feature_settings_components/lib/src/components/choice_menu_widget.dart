import 'package:flutter/material.dart';

import '../entities/setting_option_entity.dart';

class ChoiceMenuWidget<T> extends StatelessWidget {
  const ChoiceMenuWidget({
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
