import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ana = AuthUserEntity(id: 'ana-id', email: 'ana@example.com');
  const bia = AuthUserEntity(id: 'bia-id', email: 'bia@example.com');

  late InMemoryAuthSessionDatasource storage;
  late int createdAccountCount;
  late AuthAccountsRepositoryImpl repository;

  setUp(() {
    storage = InMemoryAuthSessionDatasource();
    createdAccountCount = 0;
    repository = AuthAccountsRepositoryImpl(
      storage,
      newAccountId: () => 'account-${++createdAccountCount}',
    );
  });

  Future<AuthAccountsEntity> signInToActive(AuthUserEntity user) async {
    final accounts = (await repository.load()).success;

    return (await repository.remember(accounts.activeAccountId, user)).success;
  }

  test(
    'given nothing was saved '
    'when the accounts load twice '
    'then there is one account, without a user, kept between loads',
    () async {
      final first = (await repository.load()).success;
      final second = (await repository.load()).success;

      expect(first.accounts.single.hasUser, isFalse);
      expect(second.activeAccountId, first.activeAccountId);
    },
  );

  test('given Ana is signed in '
      'when an account is added and Bia signs in to it '
      'then both are saved and Bia is active', () async {
    await signInToActive(ana);

    final added = (await repository.addAccount()).success;
    final withBia = (await repository.remember(
      added.activeAccountId,
      bia,
    )).success;

    expect(withBia.accounts.map((account) => account.email), [
      'ana@example.com',
      'bia@example.com',
    ]);
    expect(withBia.activeAccount.email, 'bia@example.com');
  });

  test('given an added account nobody signed in to '
      'when another is added '
      'then no second empty account is made', () async {
    await signInToActive(ana);
    final firstAdd = (await repository.addAccount()).success;

    final secondAdd = (await repository.addAccount()).success;

    expect(secondAdd.accounts, hasLength(2));
    expect(secondAdd.activeAccountId, firstAdd.activeAccountId);
  });

  test('given Ana and Bia '
      'when switching to Ana '
      'then Ana is active and stays active after loading again', () async {
    final withAna = await signInToActive(ana);
    final anaAccountId = withAna.activeAccountId;
    final added = (await repository.addAccount()).success;
    await repository.remember(added.activeAccountId, bia);

    await repository.switchTo(anaAccountId);

    expect(
      (await repository.load()).success.activeAccount.email,
      'ana@example.com',
    );
  });

  test('given an empty account was added and then left for Ana '
      'when the accounts load '
      'then the empty one is gone', () async {
    final withAna = await signInToActive(ana);
    await repository.addAccount();
    await repository.switchTo(withAna.activeAccountId);

    final loaded = (await repository.load()).success;

    expect(loaded.accounts.single.email, 'ana@example.com');
  });

  test('given Ana and Bia, with Bia active '
      'when Bia is removed '
      'then Ana becomes active', () async {
    await signInToActive(ana);
    final added = (await repository.addAccount()).success;
    await repository.remember(added.activeAccountId, bia);

    final remaining = (await repository.remove(added.activeAccountId)).success;

    expect(remaining.accounts.single.email, 'ana@example.com');
    expect(remaining.activeAccount.email, 'ana@example.com');
  });

  test('given only Ana '
      'when Ana is removed '
      'then a new account without a user is active', () async {
    final withAna = await signInToActive(ana);

    final remaining = (await repository.remove(
      withAna.activeAccountId,
    )).success;

    expect(remaining.accounts.single.hasUser, isFalse);
    expect(remaining.activeAccountId, isNot(withAna.activeAccountId));
  });

  test('given saved text that is not a list of accounts '
      'when the accounts load '
      'then it starts again with one account', () async {
    await storage.write('not json');

    final loaded = (await repository.load()).success;

    expect(loaded.accounts.single.hasUser, isFalse);
  });
}
