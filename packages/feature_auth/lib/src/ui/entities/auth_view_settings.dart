import 'package:flutter/widgets.dart';

import '../../domain/entities/auth_provider_enum.dart';
import 'auth_navigator.dart';
import 'auth_texts_entity.dart';

class AuthViewSettings {
  const AuthViewSettings({
    required this.textsOf,
    required this.navigator,
    this.headerBuilder,
    this.providerIconBuilder,
    this.maxContentWidth = 420,
  });

  final AuthTextsEntity Function(BuildContext context) textsOf;
  final AuthNavigator navigator;
  final WidgetBuilder? headerBuilder;
  final Widget Function(BuildContext context, AuthProviderEnum provider)?
  providerIconBuilder;
  final double maxContentWidth;
}
