import 'package:feature_settings/feature_settings.dart';

class FakeSettingsDatasource extends InMemorySettingsDatasource {
  FakeSettingsDatasource([super.initial]);

  final List<Map<String, Object?>> writes = [];
  bool isFailing = false;

  @override
  Future<Map<String, Object>> read() async {
    if (isFailing) {
      throw StateError('read');
    }

    return super.read();
  }

  @override
  Future<void> write(Map<String, Object?> changes) async {
    if (isFailing) {
      throw StateError('write');
    }

    writes.add({...changes});
    await super.write(changes);
  }
}
