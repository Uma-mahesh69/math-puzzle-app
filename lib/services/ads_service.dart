import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/app_config.dart';

abstract class AdsService {
  Future<void> initialize({required bool canRequestAds});
  Future<bool> showRewardedAd();
  Future<bool> showInterstitialAd();
  void preloadAds();
  void dispose();
}

class AdMobAdsService implements AdsService {
  AdMobAdsService(this._config);

  final AppConfig _config;
  bool _initialized = false;
  bool _canRequestAds = false;

  RewardedAd? _rewardedAd;
  bool _loadingRewarded = false;

  InterstitialAd? _interstitialAd;
  bool _loadingInterstitial = false;

  @override
  Future<void> initialize({required bool canRequestAds}) async {
    _canRequestAds = canRequestAds;
    if (!canRequestAds || _initialized) return;
    try {
      await MobileAds.instance.initialize();
      _initialized = true;
      preloadAds();
    } catch (_) {
      // Safe no-op in headless/test/offline environments.
    }
  }

  @override
  void preloadAds() {
    if (!_initialized || !_canRequestAds) return;
    _loadRewarded();
    _loadInterstitial();
  }

  Future<RewardedAd?> _loadRewarded() async {
    if (!_initialized || !_canRequestAds) return null;
    if (_rewardedAd != null) return _rewardedAd;
    if (_loadingRewarded) return null;

    _loadingRewarded = true;
    final completer = Completer<RewardedAd?>();

    RewardedAd.load(
      adUnitId: _config.adMobRewardedAndroidUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _rewardedAd = ad;
          if (!completer.isCompleted) completer.complete(ad);
        },
        onAdFailedToLoad: (error) {
          _loadingRewarded = false;
          _rewardedAd = null;
          if (!completer.isCompleted) completer.complete(null);
        },
      ),
    );

    return completer.future.timeout(
      const Duration(seconds: 8),
      onTimeout: () {
        _loadingRewarded = false;
        return null;
      },
    );
  }

  void _loadInterstitial() {
    if (!_initialized ||
        !_canRequestAds ||
        _interstitialAd != null ||
        _loadingInterstitial) {
      return;
    }

    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: _config.adMobInterstitialAndroidUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitialAd = ad;
        },
        onAdFailedToLoad: (error) {
          _loadingInterstitial = false;
          _interstitialAd = null;
        },
      ),
    );
  }

  @override
  Future<bool> showRewardedAd() async {
    if (!_initialized || !_canRequestAds) return false;
    final ad = _rewardedAd ?? await _loadRewarded();
    if (ad == null) return false;

    _rewardedAd = null;
    final completer = Completer<bool>();
    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (a, err) {
        a.dispose();
        _loadRewarded();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show(
      onUserEarnedReward: (ad, reward) {
        earned = true;
      },
    );

    return completer.future;
  }

  @override
  Future<bool> showInterstitialAd() async {
    if (!_initialized || !_canRequestAds) return false;
    final ad = _interstitialAd;
    if (ad == null) {
      _loadInterstitial();
      return false;
    }

    _interstitialAd = null;
    final completer = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete(true);
      },
      onAdFailedToShowFullScreenContent: (a, err) {
        a.dispose();
        _loadInterstitial();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    await ad.show();
    return completer.future;
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    _interstitialAd?.dispose();
    _rewardedAd = null;
    _interstitialAd = null;
  }
}
