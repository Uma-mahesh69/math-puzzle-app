import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../config/app_config.dart';
import '../models/player_progress.dart';
import '../services/ads_service.dart';
import '../services/analytics_service.dart';
import '../services/billing_service.dart';
import '../services/consent_service.dart';
import '../services/feedback_service.dart';
import '../services/storage_service.dart';

class DailyCompletionOutcome {
  const DailyCompletionOutcome({
    required this.score,
    required this.streak,
    required this.clockRollbackBlocked,
  });

  final int score;
  final int streak;
  final bool clockRollbackBlocked;
}

class GameController extends ChangeNotifier {
  GameController({
    required this.config,
    required this.storage,
    required this.ads,
    required this.consent,
    required this.billing,
    required this.analytics,
    this.feedback = const FeedbackService(),
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final AppConfig config;
  final StorageService storage;
  final AdsService ads;
  final ConsentService consent;
  final BillingService billing;
  final AnalyticsService analytics;
  final FeedbackService feedback;
  final DateTime Function() _clock;

  PlayerProgress _progress = PlayerProgress.initial();
  bool _initialized = false;
  bool _privacyOptionsRequired = false;
  int _practiceCounter = 0;

  String? _cachedDailyDateKey;
  MathGridPuzzle? _cachedDailyPuzzle;

  void Function(String message)? onBillingBanner;

  PlayerProgress get progress => _progress;
  bool get isInitialized => _initialized;
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  DateTime get nowUtc => _clock().toUtc();
  String get todayUtcKey => DailySchedule.formatUtcDate(nowUtc);
  String get yesterdayUtcKey => DailySchedule.previousUtcDateKey(todayUtcKey);
  int get todayDayNumber => DailySchedule.dayNumberForDateKey(todayUtcKey);
  Difficulty get todayDifficulty =>
      DailySchedule.difficultyForDateKey(todayUtcKey);
  Duration get timeUntilNextDaily =>
      DailySchedule.timeUntilNextDailyUtc(nowUtc);

  int get effectiveStreak => StreakRules.effectiveStreak(_progress, todayUtcKey);
  bool get isTodayDailyCompleted =>
      _progress.completedDailyDates.contains(todayUtcKey);

  bool get hasTodayDailyInProgress {
    final s = _progress.activeDailySession;
    return s != null && s.dateKey == todayUtcKey && !s.completed;
  }

  ThemeMode get themeMode {
    switch (_progress.themeModeIndex) {
      case 1:
        return ThemeMode.light;
      case 2:
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> init() async {
    if (_initialized) return;

    final loaded = await storage.loadProgress();
    final isFirstOpen = !loaded.onboardingCompleted &&
        loaded.maxUtcDateSeen == null &&
        loaded.totalScore == 0;

    _progress = StreakRules.syncDate(loaded, todayUtcKey);
    await storage.saveProgress(_progress);

    _initialized = true;
    notifyListeners();

    unawaited(_initPlatformServices(isFirstOpen: isFirstOpen));
  }

  Future<void> _initPlatformServices({required bool isFirstOpen}) async {
    await analytics.initialize(enableFirebase: config.enableFirebase);
    unawaited(analytics.logAppOpen(isFirstOpen: isFirstOpen));

    await billing.initialize(
      onEntitlementGranted: (restored) {
        unawaited(_grantAdFreeEntitlement(restored: restored));
      },
      onStatusMessage: (msg) {
        onBillingBanner?.call(msg);
      },
    );

    if (!_progress.isAdFree) {
      final canRequest = await consent.gatherConsent();
      _privacyOptionsRequired = await consent.isPrivacyOptionsRequired();
      await ads.initialize(canRequestAds: canRequest);
      notifyListeners();
    }
  }

  Future<void> _grantAdFreeEntitlement({required bool restored}) async {
    final wasAdFree = _progress.isAdFree;
    _progress = _progress.copyWith(
      isAdFree: true,
      completedPuzzlesSinceAd: 0,
    );
    await storage.saveProgress(_progress);
    ads.dispose();
    notifyListeners();

    if (!wasAdFree) {
      if (restored) {
        await analytics.logPurchaseRestored(
          productId: config.removeAdsProductId,
        );
        onBillingBanner?.call('Ad-free upgrade restored!');
      } else {
        await analytics.logPurchaseCompleted(
          productId: config.removeAdsProductId,
          price: billing.displayPrice,
        );
        onBillingBanner?.call('Ad-free & unlimited hints unlocked!');
      }
    } else if (restored) {
      onBillingBanner?.call('Your Ad-free upgrade is active.');
    }
  }

  /// Refreshes UTC date state on app resume or midnight rollover.
  Future<void> refreshUtcClock() async {
    final updated = StreakRules.syncDate(_progress, todayUtcKey);
    if (updated != _progress) {
      _progress = updated;
      await storage.saveProgress(_progress);
    }
    notifyListeners();
  }

  MathGridPuzzle getTodayDailyPuzzle() {
    final key = todayUtcKey;
    if (_cachedDailyDateKey == key && _cachedDailyPuzzle != null) {
      return _cachedDailyPuzzle!;
    }
    final puzzle = DailySchedule.generateDailyPuzzleForDateKey(key);
    _cachedDailyDateKey = key;
    _cachedDailyPuzzle = puzzle;
    return puzzle;
  }

  MathGridPuzzle getYesterdayDailyPuzzle() {
    return DailySchedule.generateDailyPuzzleForDateKey(yesterdayUtcKey);
  }

  MathGridPuzzle createPracticePuzzle(Difficulty difficulty) {
    _practiceCounter++;
    final seed =
        (nowUtc.millisecondsSinceEpoch ^ (_practiceCounter * 2654435761)) &
            0x7FFFFFFF;
    return PuzzleGenerator.generate(
      difficulty: difficulty,
      seed: seed,
      id: 'practice:${difficulty.name}:$seed',
    );
  }

  DailyPuzzleSession loadOrCreateTodayDailySession(MathGridPuzzle puzzle) {
    final saved = _progress.activeDailySession;
    if (saved != null &&
        saved.dateKey == todayUtcKey &&
        saved.gridValues.length == puzzle.size) {
      return saved;
    }
    return DailyPuzzleSession(
      dateKey: todayUtcKey,
      gridValues: puzzle.createEmptyPlayerGrid(),
      hintedCells: {},
      elapsedSeconds: 0,
      mistakes: 0,
      completed: false,
    );
  }

  Future<void> saveDailySession(DailyPuzzleSession session) async {
    _progress = _progress.copyWith(activeDailySession: session);
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<DailyCompletionOutcome> completeDailyPuzzle({
    required MathGridPuzzle puzzle,
    required Set<(int, int)> hintedCells,
    required int elapsedSeconds,
    required int mistakes,
  }) async {
    final score = DailySchedule.calculateScore(
      difficulty: puzzle.difficulty,
      elapsedSeconds: elapsedSeconds,
      hintsUsed: hintedCells.length,
      mistakes: mistakes,
    );

    final rollback = StreakRules.isClockRolledBack(_progress, todayUtcKey);
    final nextProgress = StreakRules.recordDailyCompletion(
      progress: _progress,
      todayUtcKey: todayUtcKey,
      score: score,
    );

    final completedSession = DailyPuzzleSession(
      dateKey: todayUtcKey,
      gridValues: [
        for (final row in puzzle.solution) [for (final v in row) v],
      ],
      hintedCells: hintedCells,
      elapsedSeconds: elapsedSeconds,
      mistakes: mistakes,
      completed: true,
      score: score,
    );

    _progress = nextProgress.copyWith(activeDailySession: completedSession);
    await storage.saveProgress(_progress);
    notifyListeners();

    unawaited(
      analytics.logPuzzleComplete(
        puzzleId: puzzle.id,
        solveTimeSeconds: elapsedSeconds,
        hintsUsed: hintedCells.length,
        difficulty: puzzle.difficulty.name,
      ),
    );

    return DailyCompletionOutcome(
      score: score,
      streak: effectiveStreak,
      clockRollbackBlocked: rollback,
    );
  }

  Future<int> completePracticePuzzle({
    required MathGridPuzzle puzzle,
    required Set<(int, int)> hintedCells,
    required int elapsedSeconds,
    required int mistakes,
  }) async {
    final score = DailySchedule.calculateScore(
      difficulty: puzzle.difficulty,
      elapsedSeconds: elapsedSeconds,
      hintsUsed: hintedCells.length,
      mistakes: mistakes,
    );

    final dKey = puzzle.difficulty.name;
    final solvedMap = Map<String, int>.from(_progress.practiceSolvedByDifficulty);
    solvedMap[dKey] = (solvedMap[dKey] ?? 0) + 1;

    final bestScoreMap = Map<String, int>.from(_progress.bestScoreByDifficulty);
    bestScoreMap[dKey] = max(bestScoreMap[dKey] ?? 0, score);

    final bestTimeMap = Map<String, int>.from(_progress.bestTimeByDifficulty);
    final prevTime = bestTimeMap[dKey];
    bestTimeMap[dKey] =
        prevTime == null ? elapsedSeconds : min(prevTime, elapsedSeconds);

    _progress = _progress.copyWith(
      totalScore: _progress.totalScore + score,
      practiceSolvedByDifficulty: solvedMap,
      bestScoreByDifficulty: bestScoreMap,
      bestTimeByDifficulty: bestTimeMap,
      completedPuzzlesSinceAd:
          _progress.isAdFree ? 0 : _progress.completedPuzzlesSinceAd + 1,
    );
    await storage.saveProgress(_progress);
    notifyListeners();

    unawaited(
      analytics.logPuzzleComplete(
        puzzleId: puzzle.id,
        solveTimeSeconds: elapsedSeconds,
        hintsUsed: hintedCells.length,
        difficulty: puzzle.difficulty.name,
      ),
    );
    return score;
  }

  Future<bool> requestHint({
    required String puzzleId,
    required int hintNumber,
  }) async {
    unawaited(
      analytics.logHintRequested(puzzleId: puzzleId, hintNumber: hintNumber),
    );
    if (_progress.isAdFree) {
      return true;
    }

    final earned = await ads.showRewardedAd();
    unawaited(
      analytics.logRewardedAdShown(
        puzzleId: puzzleId,
        loadedSuccess: earned,
      ),
    );
    return earned;
  }

  Future<bool> maybeShowInterstitialAfterCompletion() async {
    if (_progress.isAdFree || _progress.completedPuzzlesSinceAd < 3) {
      return false;
    }
    final countBefore = _progress.completedPuzzlesSinceAd;
    final shown = await ads.showInterstitialAd();
    if (shown) {
      _progress = _progress.copyWith(completedPuzzlesSinceAd: 0);
      await storage.saveProgress(_progress);
      notifyListeners();
      unawaited(analytics.logInterstitialShown(afterPuzzleCount: countBefore));
    }
    return shown;
  }

  Future<void> updateSettings({
    bool? soundEnabled,
    bool? hapticsEnabled,
    int? themeModeIndex,
    bool? onboardingCompleted,
  }) async {
    _progress = _progress.copyWith(
      soundEnabled: soundEnabled,
      hapticsEnabled: hapticsEnabled,
      themeModeIndex: themeModeIndex,
      onboardingCompleted: onboardingCompleted,
    );
    await storage.saveProgress(_progress);
    notifyListeners();
  }

  Future<BillingActionResult> purchaseRemoveAds() async {
    unawaited(
      analytics.logPurchaseStarted(productId: config.removeAdsProductId),
    );
    return billing.buyRemoveAds();
  }

  Future<BillingActionResult> restorePurchases() async {
    return billing.restorePurchases();
  }

  Future<void> openAdPrivacyOptions() async {
    await consent.showPrivacyOptionsForm();
    _privacyOptionsRequired = await consent.isPrivacyOptionsRequired();
    notifyListeners();
  }

  @override
  void dispose() {
    ads.dispose();
    billing.dispose();
    super.dispose();
  }
}
