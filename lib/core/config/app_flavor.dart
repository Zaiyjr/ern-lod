import 'package:flutter/foundation.dart';

/// Deployment environment flavors for **GoGoDriving**.
enum AppFlavor { dev, prod }

/// Active runtime configuration initialized by `main_dev.dart` or
/// `main_prod.dart`.
@immutable
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.appName,
    required this.apiBaseUrl,
    required this.useMockBackend,
  });

  final AppFlavor flavor;
  final String appName;
  final String apiBaseUrl;
  final bool useMockBackend;

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;

  static const dev = AppConfig(
    flavor: AppFlavor.dev,
    appName: 'GoGoDriving Dev',
    apiBaseUrl: 'http://localhost:3000',
    useMockBackend: true,
  );

  static const prod = AppConfig(
    flavor: AppFlavor.prod,
    appName: 'GoGoDriving',
    apiBaseUrl: 'https://api.gogodriving.la',
    useMockBackend: false,
  );

  static AppConfig current = dev;
}
