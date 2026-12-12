import 'package:dio/dio.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:firebase_auth_adapter/firebase_auth_adapter.dart';
import 'package:get_it/get_it.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/environment.dart';
import '../../domain/repositories/device_runtime_repository.dart';
import '../../domain/repositories/shorten_url_repository.dart';
import '../../external/datasources/device_runtime_datasource.dart';
import '../../external/datasources/shorten_url_datasource.dart';
import '../../external/interceptors/dio_failure_handling_interceptor.dart';
import '../../external/provider/shorten_url_history_provider.dart';
import '../../external/repositories/device_runtime_repository_impl.dart';
import '../../external/repositories/shorten_url_repository_impl.dart';

class AppDependencies {
  static final GetIt _app = GetIt.asNewInstance();

  static void init() {
    _init(_app);
  }

  static void _init(GetIt i) {
    final dio = Dio();

    dio.interceptors.add(DioFailureHandlingInterceptor());

    i.registerSingleton(dio);

    i.registerFactory(ShortenUrlHistoryProvider.new);

    i.registerFactory(
      () => ShortenUrlDatasource(
        dio,
        i.get(),
      ),
    );

    i.registerFactory(
      () => const DeviceRuntimeDatasource(),
    );

    i.registerFactory<DeviceRuntimeRepository>(
      () => DeviceRuntimeRepositoryImpl(
        i.get(),
      ),
    );

    i.registerFactory<ShortenUrlRepository>(
      () => ShortenUrlRepositoryImpl(i.get()),
    );

    // --

    i.registerFactory<SettingsStorage>(() {
      final preferences = SharedPreferencesAsync();

      return JsonTextSettingsStorage(
        readText: () => preferences.getString('settings'),
        writeText: (text) => preferences.setString('settings', text),
      );
    });

    // A singleton: it holds the values, and the ones waiting to be saved.
    i.registerLazySingleton(
      () => Settings(i.get(), plugins: const [AppearanceSettingsPlugin()]),
    );

    // --

    i.registerLazySingleton(
      () => SandboxInboxController(store: SandboxInboxStore()),
    );

    i.registerLazySingleton<AuthAdapter>(
      Environment.usesSandboxAuth ? () => _sandboxAuth(i) : _firebaseAuth,
    );
  }

  static AuthAdapter _sandboxAuth(GetIt i) {
    final preferences = SharedPreferencesAsync();

    return SandboxAuthAdapter.create(
      PreferencesAuthSessionStorage(
        preferences,
        storageKey: 'sandbox_auth_session',
      ),
      SandboxAuthBackend(
        SandboxAccountsDatasource(
          PreferencesAuthSessionStorage(
            preferences,
            storageKey: 'sandbox_auth_accounts',
          ),
        ),
        onMessageSent: i.get<SandboxInboxController>().receive,
        responseDelay: const Duration(milliseconds: 500),
      ),
    );
  }

  static AuthAdapter _firebaseAuth() {
    return FirebaseAuthAdapter.create(
      Dio(),
      PreferencesAuthSessionStorage(SharedPreferencesAsync()),
      settings: const FirebaseAuthSettingsEntity(
        apiKey: Environment.firebaseApiKey,
        emulatorHost: Environment.authEmulatorHost,
      ),
    );
  }

  static void restart() {
    _app.reset();
  }

  static T get<T extends Object>({
    dynamic param1,
    dynamic param2,
    String? instanceName,
    Type? type,
  }) => _app.get();

  static void registerSingleton<T extends Object>(T instance) {
    _app.registerSingleton(instance);
  }
}
