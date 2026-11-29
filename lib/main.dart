import 'package:flutter/material.dart';

import 'app.dart';
import 'config/app_config.dart';
import 'controllers/game_controller.dart';
import 'services/ads_service.dart';
import 'services/analytics_service.dart';
import 'services/billing_service.dart';
import 'services/consent_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = await AppConfig.load();
  final analytics = FirebaseAnalyticsService();
  final controller = GameController(
    config: config,
    storage: SharedPrefsStorageService(),
    ads: AdMobAdsService(config),
    consent: GoogleUmpConsentService(analytics),
    billing: PlayBillingService(config),
    analytics: analytics,
  );
  await controller.init();
  runApp(MathGridApp(controller: controller));
}
