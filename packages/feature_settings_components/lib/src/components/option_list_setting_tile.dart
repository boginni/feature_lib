import 'package:flutter/material.dart';

import '../entities/setting_option_entity.dart';

/// A choice of one with every option in view, and room beside each for
/// something of its own, such as a button to hear it before picking it.
class OptionListSettingTile<T> extends StatelessWidget {
  const OptionListSettingTile({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.trailingOf,
  });

  final T value;
  final List<SettingOptionEntity<T>> options;

  /// Null disables it.
  final ValueChanged<T>? onChanged;
  final Widget Function(SettingOptionEntity<T> option)? trailingOf;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final selected = options
        .where((option) => option.value == value)
        .firstOrNull;

    return RadioGroup<SettingOptionEntity<T>>(
      groupValue: selected,
      onChanged: (option) {
        if (option != null) {
          onChanged?.call(option.value);
        }
      },
      child: Column(
        children: [
          for (final option in options)
            RadioListTile<SettingOptionEntity<T>>(
              value: option,
              enabled: onChanged != null,
              title: Text(option.label),
              subtitle: option.description == null
                  ? null
                  : Text(option.description!),
              secondary: trailingOf?.call(option),
            ),
        ],
      ),
    );
  }
}
