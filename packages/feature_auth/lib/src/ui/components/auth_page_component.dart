import 'package:flutter/material.dart';

import '../entities/auth_view_settings.dart';

class AuthPageComponent extends StatelessWidget {
  const AuthPageComponent({
    super.key,
    required this.settings,
    required this.child,
  });

  final AuthViewSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final headerBuilder = settings.headerBuilder;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: settings.maxContentWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  if (headerBuilder != null) headerBuilder(context),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
