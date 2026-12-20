import 'dart:convert';
import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../domain/entities/auth_tokens_entity.dart';
import '../domain/entities/auth_user_entity.dart';

class AuthTokensModel {
  const AuthTokensModel(this.entity);

  final AuthTokensEntity entity;

  static AuthTokensModel? tryParse(String source) {
    final jsonResult = _decodeJson(source);
    final json = jsonResult.isFailure ? null : jsonResult.success;

    if (json is! Map<String, dynamic>) {
      return null;
    }

    final id = _toText(json['id']);
    final refreshToken = _toText(json['refreshToken']);
    final isMissingPart = id.isEmpty || refreshToken.isEmpty;

    if (isMissingPart) {
      return null;
    }

    return AuthTokensModel(
      AuthTokensEntity(
        user: AuthUserEntity(
          id: id,
          email: _toText(json['email']),
          phoneNumber: _toText(json['phoneNumber']),
          displayName: _toText(json['displayName']),
          photoUrl: _toText(json['photoUrl']),
          isEmailVerified: json['isEmailVerified'] == true,
          isGuest: json['isGuest'] == true,
        ),
        accessToken: _toText(json['accessToken']),
        refreshToken: refreshToken,
        expiresAt:
            DateTime.tryParse(_toText(json['expiresAt'])) ?? DateTime.utc(1970),
      ),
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
    final user = entity.user;

    return jsonEncode({
      'id': user.id,
      'email': user.email,
      'phoneNumber': user.phoneNumber,
      'displayName': user.displayName,
      'photoUrl': user.photoUrl,
      'isEmailVerified': user.isEmailVerified,
      'isGuest': user.isGuest,
      'accessToken': entity.accessToken,
      'refreshToken': entity.refreshToken,
      'expiresAt': entity.expiresAt.toUtc().toIso8601String(),
    });
  }
}
