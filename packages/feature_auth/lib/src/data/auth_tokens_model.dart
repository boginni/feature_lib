import 'dart:convert';

import '../domain/entities/auth_tokens_entity.dart';
import '../domain/entities/auth_user_entity.dart';

class AuthTokensModel {
  const AuthTokensModel(this.entity);

  final AuthTokensEntity entity;

  static AuthTokensModel? tryParse(String source) {
    final Object? json;

    try {
      json = jsonDecode(source);
    } on FormatException {
      return null;
    }

    if (json is! Map<String, dynamic>) {
      return null;
    }

    final id = _text(json['id']);
    final refreshToken = _text(json['refreshToken']);
    final isUsable = id.isNotEmpty && refreshToken.isNotEmpty;

    if (!isUsable) {
      return null;
    }

    return AuthTokensModel(
      AuthTokensEntity(
        user: AuthUserEntity(
          id: id,
          email: _text(json['email']),
          phoneNumber: _text(json['phoneNumber']),
          displayName: _text(json['displayName']),
          photoUrl: _text(json['photoUrl']),
          isEmailVerified: json['isEmailVerified'] == true,
          isGuest: json['isGuest'] == true,
        ),
        accessToken: _text(json['accessToken']),
        refreshToken: refreshToken,
        expiresAt:
            DateTime.tryParse(_text(json['expiresAt'])) ?? DateTime.utc(1970),
      ),
    );
  }

  static String _text(Object? value) => value is String ? value : '';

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
