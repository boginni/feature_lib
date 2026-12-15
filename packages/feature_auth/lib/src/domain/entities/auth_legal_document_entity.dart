import 'auth_legal_content_entity.dart';

class AuthLegalDocumentEntity {
  const AuthLegalDocumentEntity({
    required this.id,
    required this.title,
    required this.content,
  });

  final String id;
  final String title;
  final AuthLegalContentEntity content;
}
