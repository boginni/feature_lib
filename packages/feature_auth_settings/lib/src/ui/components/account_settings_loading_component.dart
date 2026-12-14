import 'package:flutter/material.dart';

class AccountSettingsLoadingComponent extends StatelessWidget {
  const AccountSettingsLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
