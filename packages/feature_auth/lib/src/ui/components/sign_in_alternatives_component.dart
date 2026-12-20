import 'package:flutter/material.dart';

import '../../domain/entities/auth_provider_enum.dart';
import '../entities/auth_view_settings.dart';

class SignInAlternativesComponent extends StatelessWidget {
  const SignInAlternativesComponent({
    super.key,
    required this.settings,
    required this.providers,
    required this.canUseOneTimeCode,
    required this.canContinueAsGuest,
    required this.isSubmitting,
    required this.onProviderSelected,
    required this.onOneTimeCode,
    required this.onContinueAsGuest,
  });

  final AuthViewSettings settings;
  final List<AuthProviderEnum> providers;
  final bool canUseOneTimeCode;
  final bool canContinueAsGuest;
  final bool isSubmitting;
  final ValueChanged<AuthProviderEnum> onProviderSelected;
  final VoidCallback onOneTimeCode;
  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    final texts = settings.textsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final provider in providers)
          OutlinedButton.icon(
            onPressed: isSubmitting ? null : () => onProviderSelected(provider),
            icon: settings.providerIconBuilder?.call(context, provider),
            label: Text(texts.continueWithProvider(provider.brandName)),
          ),

        if (canUseOneTimeCode)
          OutlinedButton.icon(
            onPressed: isSubmitting ? null : onOneTimeCode,
            icon: const Icon(Icons.pin_outlined),
            label: Text(texts.signInWithACode),
          ),
        if (canContinueAsGuest)
          OutlinedButton.icon(
            onPressed: isSubmitting ? null : onContinueAsGuest,
            icon: const Icon(Icons.person_outline),
            label: Text(texts.continueWithoutAnAccount),
          ),
      ],
    );
  }
}
