import 'auth_account_entity.dart';

/// The accounts saved on this device; there is always at least one, and
/// [activeAccountId] is one of them.
class AuthAccountsEntity {
  const AuthAccountsEntity({
    required this.accounts,
    required this.activeAccountId,
  });

  final List<AuthAccountEntity> accounts;
  final String activeAccountId;

  AuthAccountEntity get activeAccount =>
      accounts.firstWhere((account) => account.id == activeAccountId);

  List<AuthAccountEntity> get inactiveAccounts =>
      accounts.where((account) => account.id != activeAccountId).toList();
}
