import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/contracts/auth_accounts_repository.dart';
import '../domain/contracts/auth_session_datasource.dart';
import '../domain/entities/auth_account_entity.dart';
import '../domain/entities/auth_accounts_entity.dart';
import '../domain/entities/auth_user_entity.dart';
import 'auth_accounts_model.dart';

String _newAccountIdFromClock() =>
    'account-${DateTime.now().microsecondsSinceEpoch}';

/// Keeps the list in [storage] as JSON, like a session: pass it a
/// `PreferencesAuthSessionDatasource` with a key of its own.
class AuthAccountsRepositoryImpl implements AuthAccountsRepository {
  const AuthAccountsRepositoryImpl(
    this.storage, {
    this.newAccountId = _newAccountIdFromClock,
  });

  final AuthSessionDatasource storage;
  final String Function() newAccountId;

  @override
  Future<Result<AuthAccountsEntity>> load() async {
    try {
      final savedText = await storage.read();
      final savedAccounts = savedText == null
          ? null
          : AuthAccountsModel.tryParse(savedText)?.entity;

      if (savedAccounts == null) {
        final firstAccount = AuthAccountEntity(id: newAccountId());
        final firstAccounts = AuthAccountsEntity(
          accounts: [firstAccount],
          activeAccountId: firstAccount.id,
        );

        await storage.write(AuthAccountsModel(firstAccounts).toJson());

        return Result.success(firstAccounts);
      }

      final accountsWorthKeeping = savedAccounts.accounts
          .where(
            (account) =>
                account.hasUser || account.id == savedAccounts.activeAccountId,
          )
          .toList();

      return Result.success(
        AuthAccountsEntity(
          accounts: accountsWorthKeeping,
          activeAccountId: savedAccounts.activeAccountId,
        ),
      );
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthAccountsEntity>> addAccount() async {
    final loadResult = await load();

    if (loadResult.isFailure) {
      return loadResult;
    }

    final accounts = loadResult.success;

    if (accounts.activeAccount.hasUser == false) {
      return Result.success(accounts);
    }

    try {
      final newAccount = AuthAccountEntity(id: newAccountId());
      final accountsWithNewOne = AuthAccountsEntity(
        accounts: [...accounts.accounts, newAccount],
        activeAccountId: newAccount.id,
      );

      await storage.write(AuthAccountsModel(accountsWithNewOne).toJson());

      return Result.success(accountsWithNewOne);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthAccountsEntity>> switchTo(String accountId) async {
    final loadResult = await load();

    if (loadResult.isFailure) {
      return loadResult;
    }

    final accounts = loadResult.success;
    final isUnknownAccount = accounts.accounts.every(
      (account) => account.id != accountId,
    );

    if (isUnknownAccount) {
      return Result.success(accounts);
    }

    try {
      final switchedAccounts = AuthAccountsEntity(
        accounts: accounts.accounts,
        activeAccountId: accountId,
      );

      await storage.write(AuthAccountsModel(switchedAccounts).toJson());

      return Result.success(switchedAccounts);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthAccountsEntity>> remember(
    String accountId,
    AuthUserEntity user,
  ) async {
    final loadResult = await load();

    if (loadResult.isFailure) {
      return loadResult;
    }

    final accounts = loadResult.success;

    try {
      final accountsWithUser = AuthAccountsEntity(
        accounts: [
          for (final account in accounts.accounts)
            account.id == accountId
                ? AuthAccountEntity(
                    id: account.id,
                    userId: user.id,
                    email: user.email,
                    displayName: user.displayName,
                  )
                : account,
        ],
        activeAccountId: accounts.activeAccountId,
      );

      await storage.write(AuthAccountsModel(accountsWithUser).toJson());

      return Result.success(accountsWithUser);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  @override
  Future<Result<AuthAccountsEntity>> remove(String accountId) async {
    final loadResult = await load();

    if (loadResult.isFailure) {
      return loadResult;
    }

    final accounts = loadResult.success;
    final remainingAccounts = accounts.accounts
        .where((account) => account.id != accountId)
        .toList();
    final isRemovingActive = accounts.activeAccountId == accountId;

    try {
      final emptyAccount = AuthAccountEntity(id: newAccountId());
      final accountsAfterRemoval = remainingAccounts.isEmpty
          ? AuthAccountsEntity(
              accounts: [emptyAccount],
              activeAccountId: emptyAccount.id,
            )
          : AuthAccountsEntity(
              accounts: remainingAccounts,
              activeAccountId: isRemovingActive
                  ? remainingAccounts.first.id
                  : accounts.activeAccountId,
            );

      await storage.write(AuthAccountsModel(accountsAfterRemoval).toJson());

      return Result.success(accountsAfterRemoval);
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
