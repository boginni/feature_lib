import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('given remember me on when signing in '
      'then the session is kept after the app closes', () async {
    final disk = InMemoryAuthSessionDatasource();
    final storage = RememberableAuthSessionDatasource(disk);

    await storage.setRemembering(true);
    await storage.write('session');

    expect(await storage.read(), 'session');
    expect(await RememberableAuthSessionDatasource(disk).read(), 'session');
  });

  test('given remember me off when signing in '
      'then the session lasts only while the app is open', () async {
    final disk = InMemoryAuthSessionDatasource();
    final storage = RememberableAuthSessionDatasource(disk);

    await storage.setRemembering(false);
    await storage.write('session');

    expect(await storage.read(), 'session');
    expect(await RememberableAuthSessionDatasource(disk).read(), isNull);
  });

  test('given a remembered session when signing in again without remember me '
      'then the old one is no longer kept', () async {
    final disk = InMemoryAuthSessionDatasource({});
    final storage = RememberableAuthSessionDatasource(disk);

    await storage.write('old');
    await storage.setRemembering(false);
    await storage.write('new');

    expect(await storage.read(), 'new');
    expect(await disk.read(), isNull);
  });

  test('given a session when signing out then it is gone everywhere', () async {
    final disk = InMemoryAuthSessionDatasource();
    final storage = RememberableAuthSessionDatasource(disk);

    await storage.write('session');
    await storage.delete();

    expect(await storage.read(), isNull);
    expect(await disk.read(), isNull);
  });
}
