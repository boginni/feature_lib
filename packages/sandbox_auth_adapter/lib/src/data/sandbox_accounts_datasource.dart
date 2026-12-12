import 'package:feature_auth/feature_auth.dart';

import '../domain/entities/sandbox_account_entity.dart';
import 'sandbox_accounts_model.dart';

class SandboxAccountsDatasource {
  const SandboxAccountsDatasource(
    this.storage, {
    this.initialAccounts = const [],
  });

  final AuthSessionStorage storage;
  final List<SandboxAccountEntity> initialAccounts;

  Future<SandboxAccountEntity?> withId(String id) =>
      _firstWhere((account) => account.user.id == id);

  Future<SandboxAccountEntity?> withEmail(String email) => _firstWhere(
    (account) =>
        email.isNotEmpty &&
        account.user.email.toLowerCase() == email.toLowerCase(),
  );

  Future<SandboxAccountEntity?> withPhoneNumber(String phoneNumber) =>
      _firstWhere((account) => account.user.phoneNumber == phoneNumber);

  Future<void> save(SandboxAccountEntity account) async {
    final otherAccounts = (await _readAll()).where(
      (other) => other.user.id != account.user.id,
    );

    await storage.write(
      SandboxAccountsModel([...otherAccounts, account]).toJson(),
    );
  }

  Future<SandboxAccountEntity?> _firstWhere(
    bool Function(SandboxAccountEntity account) matches,
  ) async {
    for (final account in await _readAll()) {
      if (matches(account)) {
        return account;
      }
    }

    return null;
  }

  Future<List<SandboxAccountEntity>> _readAll() async {
    final source = await storage.read();

    if (source == null) {
      return initialAccounts;
    }

    return SandboxAccountsModel.tryParse(source)?.accounts ?? initialAccounts;
  }
}
