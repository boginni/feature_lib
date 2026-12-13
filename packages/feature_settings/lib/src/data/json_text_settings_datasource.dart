import 'dart:convert';

import '../domain/contracts/settings_datasource.dart';

/// All the settings as one JSON text, kept wherever the app says.
class JsonTextSettingsDatasource implements SettingsDatasource {
  const JsonTextSettingsDatasource({
    required this.readText,
    required this.writeText,
  });

  final Future<String?> Function() readText;
  final Future<void> Function(String text) writeText;

  @override
  Future<Map<String, Object>> read() async {
    final text = await readText();

    if (text == null || text.isEmpty) {
      return {};
    }

    final json = jsonDecode(text) as Map<String, dynamic>;

    return {
      for (final MapEntry(:key, :value) in json.entries)
        if (value is Object) key: value,
    };
  }

  @override
  Future<void> write(Map<String, Object?> changes) async {
    final values = {...await read(), ...changes}
      ..removeWhere((key, value) => value == null);

    await writeText(jsonEncode(values));
  }
}
