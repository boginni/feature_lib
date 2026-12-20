import 'dart:convert';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/entities/auth_account_entity.dart';
import '../domain/entities/auth_accounts_entity.dart';

class AuthAccountsModel {
  const AuthAccountsModel(this.entity);

  final AuthAccountsEntity entity;

  /// Null for anything that isn't a saved list with its active account in it.
  static AuthAccountsModel? tryParse(String source) {
    final jsonResult = _decodeJson(source);
    final json = jsonResult.isFailure ? null : jsonResult.success;

    if (json is! Map<String, dynamic>) {
      return null;
    }

    final accountItems = json['accounts'];

    if (accountItems is! List<dynamic>) {
      return null;
    }

    final accounts = accountItems
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => AuthAccountEntity(
            id: _toText(item['id']),
            userId: _toText(item['userId']),
            email: _toText(item['email']),
            displayName: _toText(item['displayName']),
          ),
        )
        .where((account) => account.id.isNotEmpty)
        .toList();
    final activeAccountId = _toText(json['activeAccountId']);
    final isActiveAccountMissing = accounts.every(
      (account) => account.id != activeAccountId,
    );

    if (isActiveAccountMissing) {
      return null;
    }

    return AuthAccountsModel(
      AuthAccountsEntity(accounts: accounts, activeAccountId: activeAccountId),
    );
  }

  static String _toText(Object? jsonField) =>
      jsonField is String ? jsonField : '';

  static Result<Object?> _decodeJson(String source) {
    try {
      return Result.success(jsonDecode(source));
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  String toJson() {
    return jsonEncode({
      'activeAccountId': entity.activeAccountId,
      'accounts': [
        for (final account in entity.accounts)
          {
            'id': account.id,
            'userId': account.userId,
            'email': account.email,
            'displayName': account.displayName,
          },
      ],
    });
  }
}
