import 'package:mathgrid_daily/models/player_progress.dart';
import 'package:mathgrid_daily/services/ads_service.dart';
import 'package:mathgrid_daily/services/analytics_service.dart';
import 'package:mathgrid_daily/services/billing_service.dart';
import 'package:mathgrid_daily/services/consent_service.dart';
import 'package:mathgrid_daily/services/storage_service.dart';

class InMemoryStorageService implements StorageService {
  InMemoryStorageService([PlayerProgress? initial])
      : progress = initial ?? PlayerProgress.initial();

  PlayerProgress progress;

  @override
  Future<PlayerProgress> loadProgress() async => progress;

  @override
  Future<void> saveProgress(PlayerProgress p) async {
    progress = p;
  }
}

class FakeAdsService implements AdsService {
  bool initialized = false;
  bool canRequestAds = false;
  bool nextRewardedSucceeds = true;
  bool nextInterstitialSucceeds = true;
  int rewardedCalls = 0;
  int interstitialCalls = 0;
  bool disposed = false;

  @override
  Future<void> initialize({required bool canRequestAds}) async {
    this.canRequestAds = canRequestAds;
    initialized = canRequestAds;
  }

  @override
  void preloadAds() {}

  @override
  Future<bool> showRewardedAd() async {
    rewardedCalls++;
    return nextRewardedSucceeds;
  }

  @override
  Future<bool> showInterstitialAd() async {
    interstitialCalls++;
    return nextInterstitialSucceeds;
  }

  @override
  void dispose() {
    disposed = true;
  }
}

class FakeConsentService implements ConsentService {
  bool canRequest = true;
  bool privacyRequired = false;
  bool privacyFormShown = false;

  @override
  Future<bool> gatherConsent() async => canRequest;

  @override
  Future<bool> isPrivacyOptionsRequired() async => privacyRequired;

  @override
  Future<void> showPrivacyOptionsForm() async {
    privacyFormShown = true;
  }
}

class FakeBillingService implements BillingService {
  bool storeAvailable = true;
  bool hasPlayEntitlement = false;
  void Function(bool restored)? _onGranted;
  void Function(String msg)? _onMsg;

  @override
  String get displayPrice => r'$2.99';

  @override
  bool get isStoreAvailable => storeAvailable;

  @override
  Future<void> initialize({
    required void Function(bool restored) onEntitlementGranted,
    required void Function(String message) onStatusMessage,
  }) async {
    _onGranted = onEntitlementGranted;
    _onMsg = onStatusMessage;
    if (storeAvailable && hasPlayEntitlement) {
      _onGranted?.call(true);
    }
  }

  @override
  Future<BillingActionResult> buyRemoveAds() async {
    if (!storeAvailable) return BillingActionResult.storeUnavailable;
    hasPlayEntitlement = true;
    _onGranted?.call(false);
    return BillingActionResult.started;
  }

  @override
  Future<BillingActionResult> restorePurchases() async {
    if (!storeAvailable) return BillingActionResult.storeUnavailable;
    if (hasPlayEntitlement) {
      _onGranted?.call(true);
    } else {
      _onMsg?.call('No previous purchases found.');
    }
    return BillingActionResult.started;
  }

  @override
  void dispose() {}
}

class FakeAnalyticsService implements AnalyticsService {
  final List<(String name, Map<String, Object?> params)> events = [];

  @override
  Future<void> initialize({required bool enableFirebase}) async {}

  @override
  Future<void> logAppOpen({required bool isFirstOpen}) async {
    events.add(('app_open', {'is_first_open': isFirstOpen ? 1 : 0}));
  }

  @override
  Future<void> logOnboardingComplete({required bool skipped}) async {
    events.add(('onboarding_complete', {'skipped': skipped ? 1 : 0}));
  }

  @override
  Future<void> logConsentGranted({required String consentMode}) async {
    events.add(('consent_granted', {'personalised_or_non': consentMode}));
  }

  @override
  Future<void> logConsentShown() async {
    events.add(('consent_shown', {}));
  }

  @override
  Future<void> logHintRequested({
    required String puzzleId,
    required int hintNumber,
  }) async {
    events.add((
      'hint_requested',
      {'puzzle_id': puzzleId, 'hint_number': hintNumber},
    ));
  }

  @override
  Future<void> logInterstitialShown({required int afterPuzzleCount}) async {
    events.add(
      ('interstitial_shown', {'after_puzzle_count': afterPuzzleCount}),
    );
  }

  @override
  Future<void> logPurchaseCompleted({
    required String productId,
    required String price,
  }) async {
    events.add(('purchase_completed', {'product_id': productId, 'price': price}));
  }

  @override
  Future<void> logPurchaseRestored({required String productId}) async {
    events.add(('purchase_restored', {'product_id': productId}));
  }

  @override
  Future<void> logPurchaseStarted({required String productId}) async {
    events.add(('purchase_started', {'product_id': productId}));
  }

  @override
  Future<void> logPuzzleAbandon({
    required String gameId,
    required String puzzleId,
    required int timeSpentSeconds,
    required int cellsFilled,
  }) async {
    events.add((
      'puzzle_abandon',
      {
        'game_id': gameId,
        'puzzle_id': puzzleId,
        'time_spent': timeSpentSeconds,
        'cells_filled': cellsFilled,
      },
    ));
  }

  @override
  Future<void> logPuzzleComplete({
    required String gameId,
    required String puzzleId,
    required int solveTimeSeconds,
    required int hintsUsed,
    required String difficulty,
    required int score,
    required int stars,
  }) async {
    events.add((
      'puzzle_complete',
      {
        'game_id': gameId,
        'puzzle_id': puzzleId,
        'solve_time_seconds': solveTimeSeconds,
        'hints_used': hintsUsed,
        'difficulty': difficulty,
        'score': score,
        'stars': stars,
      },
    ));
  }

  @override
  Future<void> logPuzzleStart({
    required String gameId,
    required String puzzleType,
    required String difficulty,
    required String puzzleId,
  }) async {
    events.add((
      'puzzle_start',
      {
        'game_id': gameId,
        'puzzle_type': puzzleType,
        'difficulty': difficulty,
        'puzzle_id': puzzleId,
      },
    ));
  }

  @override
  Future<void> logTriadComplete({
    required String dateKey,
    required int totalScore,
    required int streak,
  }) async {
    events.add((
      'triad_complete',
      {'date_key': dateKey, 'total_score': totalScore, 'streak': streak},
    ));
  }

  @override
  Future<void> logChallengeCreated({
    required String gameId,
    required String difficulty,
  }) async {
    events.add((
      'challenge_created',
      {'game_id': gameId, 'difficulty': difficulty},
    ));
  }

  @override
  Future<void> logChallengeCompleted({
    required String gameId,
    required String difficulty,
    required bool won,
  }) async {
    events.add((
      'challenge_completed',
      {'game_id': gameId, 'difficulty': difficulty, 'won': won ? 1 : 0},
    ));
  }

  @override
  Future<void> logRewardedAdShown({
    required String puzzleId,
    required bool loadedSuccess,
  }) async {
    events.add((
      'rewarded_ad_shown',
      {'puzzle_id': puzzleId, 'ad_loaded_success': loadedSuccess ? 1 : 0},
    ));
  }

  @override
  Future<void> logShareTapped({
    required String puzzleId,
    required String shareMethod,
  }) async {
    events.add((
      'share_tapped',
      {'puzzle_id': puzzleId, 'share_method': shareMethod},
    ));
  }

  @override
  Future<void> recordError(Object error, StackTrace stack) async {}
}
