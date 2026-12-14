import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth_settings/feature_auth_settings.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../auth/app_account_settings_texts.dart';
import '../../auth/routes/sign_up_route.dart';
import '../components/appearance_settings_component.dart';
import '../components/settings_failure_component.dart';
import '../controllers/settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    required this.authSettings,
  });

  final SettingsController controller;
  final AuthViewSettings authSettings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsController get controller => widget.controller;

  Settings get settings => controller.settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.init());
  }

  @override
  void dispose() {
    controller.store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
      ),
      body: StreamBuilder(
        stream: settings.changes,
        builder: (context, snapshot) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (settings.failure != null) const SettingsFailureComponent(),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller.store,
                  builder: (context, child) {
                    return SettingsAdaptiveView(
                      selectedId: controller.store.selectedSection,
                      onSelect: controller.selectSection,
                      sections: _settingsSections(context),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<SettingsSectionEntity> _settingsSections(BuildContext context) {
    return [
      SettingsSectionEntity(
        id: 'appearance',
        title: context.l10n.appearance,
        icon: Icons.palette_outlined,
        children: [
          AppearanceSettingsComponent(
            themeMode: settings.get(AppearanceSettings.themeMode),
            language: settings.get(AppearanceSettings.language),
            onThemeModeChanged: controller.setThemeMode,
            onLanguageChanged: controller.setLanguage,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'account',
        title: context.l10n.account,
        icon: Icons.person_outline,
        children: [
          AccountSettingsView(
            controller: controller.accountController,
            authSettings: widget.authSettings,
            texts: getAppAccountSettingsTexts(context),
            onUpgradeGuest: () =>
                context.pushRoute(SignUpRoute(isUpgradingGuest: true)),
          ),
        ],
      ),
    ];
  }
}
