import 'package:flutter/material.dart';

import 'app.dart';
import 'core/config/app_flavor.dart';
import 'injection_container.dart';

Future<void> main() async {
  AppConfig.current = AppConfig.prod;
  WidgetsFlutterBinding.ensureInitialized();

  await initInjection();

  runApp(const RideBookingApp());
}
