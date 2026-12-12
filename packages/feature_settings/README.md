# feature_settings

An app's saved settings, and nothing else: typed values with defaults, read anywhere, changed
at once and saved shortly after. Pure Dart, with no UI and no state management, so it can be
used from any layer and with any of them. `feature_settings_components` has rows and layouts
for the page; neither package knows the other.

## Declaring an app's settings

One plugin per app says which settings it has:

```dart
class PianoSettings extends SettingsPlugin {
  const PianoSettings();

  static const naming = EnumSettingEntity<NoteNamingEnum>(
    'naming',
    values: NoteNamingEnum.values,
    defaultValue: NoteNamingEnum.letters,
  );
  static const hasEffects = BoolSettingEntity('effects', defaultValue: true);

  @override
  List<SettingEntity<Object?>> get settings => const [naming, hasEffects];
}
```

`BoolSettingEntity`, `IntSettingEntity`, `NumberSettingEntity`, `TextSettingEntity`,
`OptionalTextSettingEntity` and `EnumSettingEntity` are ready. For anything else, extend
`SettingEntity` with how it is saved (`encode`) and read (`decode`).

## Using them

```dart
final settings = Settings(
  storage,
  plugins: const [AppearanceSettingsPlugin(), PianoSettings()],
);

await settings.load();                                       // before the first frame

settings.get(PianoSettings.naming);
settings.set(PianoSettings.naming, NoteNamingEnum.solfege);
settings.reset(PianoSettings.naming);
settings.watch(PianoSettings.naming).listen(sheet.setNaming); // its value now, then each change

await settings.flush();                                      // before the app closes
```

- `changes` tells that something changed: `StreamBuilder(stream: settings.changes, ...)`, or
  listen to it from a store, a Cubit or anything else.
- `set` shows everywhere at once and is saved `saveDelay` (300 ms) after the last change, all
  the waiting ones in one write.
- A save that fails keeps the values and tries them again with the next change. `failure` is
  what went wrong, until a load or save works; `failures` is the same as a stream.
- Not for what isn't a saved choice: connected devices, an account, a list of files.

## Where they are saved

`JsonTextSettingsStorage` keeps them as one JSON text wherever the app says:

```dart
JsonTextSettingsStorage(
  readText: () => preferences.getString('settings'),
  writeText: (text) => preferences.setString('settings', text),
)
```

Or implement `SettingsStorage` over a file, a database or a server. It is plain text: no
passwords or keys.

## Changing one little thing

A setting with the key of an earlier plugin's takes its place, and everything that reads the
usual one gets the new default, storage key or format:

```dart
class DarkByDefaultSettings extends SettingsPlugin {
  const DarkByDefaultSettings();

  @override
  List<SettingEntity<Object?>> get settings => const [
    EnumSettingEntity<ThemeModeEnum>(
      'themeMode',
      values: ThemeModeEnum.values,
      defaultValue: ThemeModeEnum.dark,
      storageKey: 'theme_mode',
    ),
  ];
}

plugins: const [AppearanceSettingsPlugin(), DarkByDefaultSettings()]
```

Write the enum's type out, as above: inside the list Dart would guess `Enum`.
