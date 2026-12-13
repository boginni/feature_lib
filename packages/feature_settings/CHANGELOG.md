## Unreleased

- **Renamed:** `SettingsStorage` → `SettingsDatasource`, `JsonTextSettingsStorage` → `JsonTextSettingsDatasource`, `InMemorySettingsStorage` → `InMemorySettingsDatasource`.
- `AppearanceSettingsPlugin` is gone: `AppearanceSettings` is the plugin, and still holds `themeMode` and `language`.
- `Settings.close()` returns the last save's `Result`.

## 0.1.0

- `Settings`: typed values with defaults, read, changed and watched as streams, and saved after a short delay.
- `SettingsPlugin`, with `AppearanceSettingsPlugin` for theme and language.
- `SettingsStorage`, with `JsonTextSettingsStorage` and `InMemorySettingsStorage`.
