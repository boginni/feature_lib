# feature_settings_components

Rows, groups and layouts for a settings page. Each takes a value and a callback and keeps
nothing, so it works with any state management, with `feature_settings` or without it. Use
all of it, or two rows inside a page of your own.

```dart
SettingsGroupComponent(
  title: l10n.sound,
  children: [
    SwitchSettingTile(
      title: l10n.effects,
      value: settings.get(PianoSettings.hasEffects),
      onChanged: (value) => settings.set(PianoSettings.hasEffects, value),
    ),
    // Not a saved setting: the metronome's own store.
    ChoiceSettingTile<int>(
      title: l10n.beats_per_bar,
      value: metronome.beatsPerBar,
      options: [for (final beats in [2, 3, 4]) SettingOptionEntity(value: beats, label: '$beats')],
      onChanged: metronomeController.setBeatsPerBar,
    ),
  ],
)
```

| Row | For |
| --- | --- |
| `SwitchSettingTile` | On or off |
| `ChoiceSettingTile` | One of a few: segments up to three options, a menu past that, or as `style` says |
| `OptionListSettingTile` | One of a few, all in view, with a button of its own beside each |
| `SliderSettingTile` | A number; `onChanged` while dragging, `onChangeEnd` once |
| `TextSettingTile` | Text, with the app's `TextEditingController` |
| `ActionSettingTile` | Opens or does something |
| `SettingTileComponent` | Any other control, with the same look |

A null `onChanged` disables a row. Most take an `error` to show under them.

| Layout | Shows |
| --- | --- |
| `SettingsListLayout` | Every section, one under the other |
| `SettingsSplitLayout` | The sections' names at the side, one section open |
| `SettingsAdaptiveLayout` | Split when wide, a list when not |
| `SettingsDialogLayout` | A dialog's title, close button and fixed size, around any of them |

The layouts take `SettingsSectionEntity`s, whose `children` are any widgets. The selected
section is the app's to keep. Nothing here is translated, and the colors follow `ThemeData`.

`lib/src/ui/settings/` in this repository's app is a page to copy and change.
