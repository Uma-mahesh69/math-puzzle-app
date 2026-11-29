import 'dart:convert';

import 'package:flutter/services.dart';

/// Runtime configuration loaded from local git-ignored overrides
/// (`assets/config/app_config.local.json`), falling back to the committed
/// test-mode example (`assets/config/app_config.example.json`) and `--dart-define`.
class AppConfig {
  const AppConfig({
    required this.adMobRewardedAndroidUnitId,
    required this.adMobInterstitialAndroidUnitId,
    required this.removeAdsProductId,
    required this.removeAdsFallbackPrice,
    required this.privacyPolicyUrl,
    required this.enableFirebase,
  });

  /// Official Google Android test ad unit IDs (safe defaults).
  static const defaultTestRewardedId =
      'ca-app-pub-3940256099942544/5224354917';
  static const defaultTestInterstitialId =
      'ca-app-pub-3940256099942544/1033173712';
  static const defaultProductId = 'remove_ads_pro';
  static const defaultPrice = r'$2.99';
  static const defaultPrivacyUrl =
      'https://example.github.io/mathgrid-daily/privacy-policy.html';

  factory AppConfig.defaults() => const AppConfig(
        adMobRewardedAndroidUnitId: defaultTestRewardedId,
        adMobInterstitialAndroidUnitId: defaultTestInterstitialId,
        removeAdsProductId: defaultProductId,
        removeAdsFallbackPrice: defaultPrice,
        privacyPolicyUrl: defaultPrivacyUrl,
        enableFirebase: false,
      );

  final String adMobRewardedAndroidUnitId;
  final String adMobInterstitialAndroidUnitId;
  final String removeAdsProductId;
  final String removeAdsFallbackPrice;
  final String privacyPolicyUrl;
  final bool enableFirebase;

  static Future<AppConfig> load({AssetBundle? bundle}) async {
    final assetBundle = bundle ?? rootBundle;
    Map<String, dynamic> jsonMap = {};

    for (final path in const [
      'assets/config/app_config.local.json',
      'assets/config/app_config.example.json',
    ]) {
      try {
        final raw = await assetBundle.loadString(path);
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          jsonMap = decoded;
          break;
        }
      } catch (_) {
        // Optional local override or asset missing in unit tests: continue.
      }
    }

    const envRewarded = String.fromEnvironment('ADMOB_REWARDED_UNIT_ID');
    const envInterstitial =
        String.fromEnvironment('ADMOB_INTERSTITIAL_UNIT_ID');
    const envProduct = String.fromEnvironment('REMOVE_ADS_PRODUCT_ID');
    const envPrivacy = String.fromEnvironment('PRIVACY_POLICY_URL');
    const envFirebase = String.fromEnvironment('ENABLE_FIREBASE');

    String pickString(String env, String key, String fallback) {
      if (env.isNotEmpty) return env;
      final val = jsonMap[key];
      if (val is String && val.trim().isNotEmpty) return val.trim();
      return fallback;
    }

    bool pickBool(String env, String key, bool fallback) {
      if (env.isNotEmpty) return env.toLowerCase() == 'true';
      final val = jsonMap[key];
      if (val is bool) return val;
      return fallback;
    }

    return AppConfig(
      adMobRewardedAndroidUnitId: pickString(
        envRewarded,
        'adMobRewardedAndroidUnitId',
        defaultTestRewardedId,
      ),
      adMobInterstitialAndroidUnitId: pickString(
        envInterstitial,
        'adMobInterstitialAndroidUnitId',
        defaultTestInterstitialId,
      ),
      removeAdsProductId: pickString(
        envProduct,
        'removeAdsProductId',
        defaultProductId,
      ),
      removeAdsFallbackPrice: pickString(
        '',
        'removeAdsFallbackPrice',
        defaultPrice,
      ),
      privacyPolicyUrl: pickString(
        envPrivacy,
        'privacyPolicyUrl',
        defaultPrivacyUrl,
      ),
      enableFirebase: pickBool(envFirebase, 'enableFirebase', false),
    );
  }
}
