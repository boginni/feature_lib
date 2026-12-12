import 'package:feature_settings/feature_settings.dart';
import 'package:test/test.dart';

import '../../fakes/fake_settings_storage.dart';

class _AudioSettings extends SettingsPlugin {
  const _AudioSettings();

  static const isSoundOn = BoolSettingEntity('isSoundOn', defaultValue: true);
  static const volume = IntSettingEntity('volume', defaultValue: 50);

  @override
  List<SettingEntity<Object?>> get settings => const [isSoundOn, volume];
}

class _LouderDarkSettings extends SettingsPlugin {
  const _LouderDarkSettings();

  @override
  List<SettingEntity<Object?>> get settings => const [
    IntSettingEntity('volume', defaultValue: 80),
    EnumSettingEntity<ThemeModeEnum>(
      'themeMode',
      values: ThemeModeEnum.values,
      defaultValue: ThemeModeEnum.dark,
      storageKey: 'theme_mode',
    ),
  ];
}

void main() {
  late FakeSettingsStorage storage;
  late Settings settings;

  Settings settingsWith(List<SettingsPlugin> plugins) => Settings(
    storage,
    plugins: plugins,
    saveDelay: const Duration(milliseconds: 20),
  );

  setUp(() {
    storage = FakeSettingsStorage();
    settings = settingsWith(const [
      AppearanceSettingsPlugin(),
      _AudioSettings(),
    ]);
  });

  test('given quick changes when the delay passes '
      'then each is seen at once and all are saved in one write', () async {
    settings
      ..set(_AudioSettings.volume, 60)
      ..set(_AudioSettings.volume, 70)
      ..set(_AudioSettings.isSoundOn, false);

    expect(settings.get(_AudioSettings.volume), 70);
    expect(settings.get(_AudioSettings.isSoundOn), isFalse);
    expect(storage.writes, isEmpty);

    await Future<void>.delayed(const Duration(milliseconds: 60));

    expect(storage.writes, [
      {'volume': 70, 'isSoundOn': false},
    ]);
  });

  test('given a change not saved yet when flushed '
      'then it is saved without waiting', () async {
    settings.set(_AudioSettings.volume, 10);

    await settings.flush();

    expect(storage.values, {'volume': 10});
  });

  test('given a change not saved yet when loading '
      'then the change wins over what was stored', () async {
    storage.values['volume'] = 5;
    settings.set(_AudioSettings.volume, 10);

    await settings.load();

    expect(settings.get(_AudioSettings.volume), 10);
  });

  test('given a save that fails when changing something else '
      'then nothing is lost and both are saved', () async {
    storage
      ..values['themeMode'] = 'dark'
      ..isFailing = false;
    await settings.load();
    final failures = <Object>[];
    settings.failures.listen(failures.add);

    storage.isFailing = true;
    settings.set(_AudioSettings.isSoundOn, false);
    final failed = await settings.flush();

    expect(failed.isFailure, isTrue);
    expect(settings.failure, isNotNull);
    expect(settings.get(AppearanceSettings.themeMode), ThemeModeEnum.dark);
    expect(settings.get(_AudioSettings.isSoundOn), isFalse);

    storage.isFailing = false;
    settings.set(_AudioSettings.volume, 1);
    await settings.flush();

    expect(failures, hasLength(1));
    expect(settings.failure, isNull);
    expect(storage.values, {
      'themeMode': 'dark',
      'isSoundOn': false,
      'volume': 1,
    });
  });

  test('given a storage that cannot be read when loading '
      'then the failure is returned and the defaults stay', () async {
    storage.isFailing = true;

    final result = await settings.load();

    expect(result.isFailure, isTrue);
    expect(settings.get(_AudioSettings.volume), 50);
  });

  test('given a watched setting when it and others change '
      'then it gives its value now and each different one', () async {
    final volumes = <int>[];
    settings.watch(_AudioSettings.volume).listen(volumes.add);
    await pumpEventQueue();

    settings.set(_AudioSettings.volume, 60);
    await pumpEventQueue();
    settings.set(_AudioSettings.isSoundOn, false);
    await pumpEventQueue();
    settings.reset(_AudioSettings.volume);
    await pumpEventQueue();

    expect(volumes, [50, 60, 50]);
  });

  test('given a later plugin replacing settings when read by the usual name '
      'then its default and storage key are used', () async {
    settings = settingsWith(const [
      AppearanceSettingsPlugin(),
      _AudioSettings(),
      _LouderDarkSettings(),
    ]);

    expect(settings.get(_AudioSettings.volume), 80);
    expect(settings.get(AppearanceSettings.themeMode), ThemeModeEnum.dark);

    settings.set(AppearanceSettings.themeMode, ThemeModeEnum.light);
    await settings.flush();

    expect(storage.values, {'theme_mode': 'light'});
  });

  test('given a setting no plugin declares when read '
      'then it says so', () {
    expect(
      () => settings.get(const BoolSettingEntity('forgotten')),
      throwsArgumentError,
    );
  });

  test('given the language when cleared then it follows the system', () async {
    settings.set(AppearanceSettings.language, 'pt');
    await settings.flush();
    expect(storage.values, {'language': 'pt'});

    settings.set(AppearanceSettings.language, null);
    await settings.flush();
    expect(settings.get(AppearanceSettings.language), isNull);
    expect(storage.values, isEmpty);
  });
}
