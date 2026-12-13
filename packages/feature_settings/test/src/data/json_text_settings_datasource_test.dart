import 'package:feature_settings/feature_settings.dart';
import 'package:test/test.dart';

void main() {
  String? text;
  late JsonTextSettingsDatasource storage;

  setUp(() {
    text = '{"naming":"solfege","other":[1]}';
    storage = JsonTextSettingsDatasource(
      readText: () async => text,
      writeText: (written) async => text = written,
    );
  });

  test('given a saved text when some keys are written '
      'then the others stay', () async {
    await storage.write({'volume': 3, 'naming': null});

    expect(text, '{"other":[1],"volume":3}');
  });

  test('given a text that is not JSON when written '
      'then it fails and the text is left alone', () async {
    text = '{"naming":';

    await expectLater(storage.write({'volume': 3}), throwsFormatException);

    expect(text, '{"naming":');
  });

  test('given nothing saved when read then it is empty', () async {
    text = null;

    expect(await storage.read(), isEmpty);
  });
}
