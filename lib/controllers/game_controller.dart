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

class GameRunOutcome {
  const GameRunOutcome({
    required this.score,
    required this.stars,
    required this.xpEarned,
    required this.leveledUp,
    required this.newLevel,
    required this.newRankTitle,
    required this.unlockedMilestones,
    required this.completedTriadNow,
    required this.streak,
    required this.clockRollbackBlocked,
  });

  final int score;
  final int stars;
  final int xpEarned;
  final bool leveledUp;
  final int newLevel;
  final String newRankTitle;
  final List<String> unlockedMilestones;
  final bool completedTriadNow;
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
  int _seedCounter = 0;

  String? _cachedDailyDateKey;
  MathGridPuzzle? _cachedDailyPuzzle;
  GameRunOutcome? _lastRunOutcome;

  void Function(String message)? onBillingBanner;

  PlayerProgress get progress => _progress;
  GameRunOutcome? get lastRunOutcome => _lastRunOutcome;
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

  GameId get todayTriadStage2Game =>
      DailySchedule.triadStage2GameForDateKey(todayUtcKey);

  List<GameId> get todayTriadOrder => [
        GameId.opsSprint,
        todayTriadStage2Game,
        GameId.mathGrid,
      ];

  DailyTriadState get todayTriadState {
    final s = _progress.dailyTriadState;
    if (s != null && s.dateKey == todayUtcKey) return s;
    return DailyTriadState(
      dateKey: todayUtcKey,
      stageScores: const {},
      triadBonusAwarded: false,
    );
  }

  bool isTriadStageDone(GameId game) =>
      todayTriadState.stageScores.containsKey(game.storageKey);

  bool get isTodayTriadComplete =>
      todayTriadState.isTriadComplete(todayTriadStage2Game);

  GameId? get nextPendingTriadStage {
    for (final g in todayTriadOrder) {
      if (!isTriadStageDone(g)) return g;
    }
    return null;
  }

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
        loaded.totalScore == 0 &&
        loaded.xp == 0;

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
        onBillingBanner?.call('MindForge Pro unlocked: Ad-free & unlimited hints!');
      }
    } else if (restored) {
      onBillingBanner?.call('Your MindForge Pro upgrade is active.');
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

  int nextPracticeSeed() {
    _seedCounter++;
    return (nowUtc.millisecondsSinceEpoch ^ (_seedCounter * 2654435761)) &
        0x7FFFFFFF;
  }

  int dailySeedFor(GameId gameId) =>
      DailySchedule.dailySeedForGame(gameId, todayUtcKey);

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

  MathGridPuzzle createPracticePuzzle(Difficulty difficulty, {int? seed}) {
    final chosenSeed = seed ?? nextPracticeSeed();
    return PuzzleGenerator.generate(
      difficulty: difficulty,
      seed: chosenSeed,
      id: 'practice:${difficulty.name}:$chosenSeed',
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
    bool partOfTriad = false,
    bool isChallenge = false,
    bool wonChallenge = false,
  }) async {
    final score = DailySchedule.calculateScore(
      difficulty: puzzle.difficulty,
      elapsedSeconds: elapsedSeconds,
      hintsUsed: hintedCells.length,
      mistakes: mistakes,
    );

    final par = puzzle.difficulty.parSeconds;
    final stars = (hintedCells.isEmpty && mistakes <= 1 && elapsedSeconds <= par)
        ? 3
        : (hintedCells.length <= 1 ? 2 : 1);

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
    _progress = _progress.copyWith(activeDailySession: completedSession);

    final runOutcome = await recordCompletedRun(
      gameId: GameId.mathGrid,
      difficulty: puzzle.difficulty,
      puzzleId: puzzle.id,
      score: score,
      stars: stars,
      elapsedSeconds: elapsedSeconds,
      hintsUsed: hintedCells.length,
      isDaily: true,
      isTriadStage: partOfTriad,
      isChallenge: isChallenge,
      wonChallenge: wonChallenge,
      pureDeduction: hintedCells.isEmpty && mistakes == 0,
    );

    return DailyCompletionOutcome(
      score: score,
      streak: runOutcome.streak,
      clockRollbackBlocked: runOutcome.clockRollbackBlocked,
    );
  }

  Future<int> completePracticePuzzle({
    required MathGridPuzzle puzzle,
    required Set<(int, int)> hintedCells,
    required int elapsedSeconds,
    required int mistakes,
    bool isChallenge = false,
    bool wonChallenge = false,
  }) async {
    final score = DailySchedule.calculateScore(
      difficulty: puzzle.difficulty,
      elapsedSeconds: elapsedSeconds,
      hintsUsed: hintedCells.length,
      mistakes: mistakes,
    );
    final par = puzzle.difficulty.parSeconds;
    final stars = (hintedCells.isEmpty && mistakes <= 1 && elapsedSeconds <= par)
        ? 3
        : (hintedCells.length <= 1 ? 2 : 1);

    await recordCompletedRun(
      gameId: GameId.mathGrid,
      difficulty: puzzle.difficulty,
      puzzleId: puzzle.id,
      score: score,
      stars: stars,
      elapsedSeconds: elapsedSeconds,
      hintsUsed: hintedCells.length,
      isDaily: false,
      isTriadStage: false,
      isChallenge: isChallenge,
      wonChallenge: wonChallenge,
      pureDeduction: hintedCells.isEmpty && mistakes == 0,
    );
    return score;
  }

  Future<GameRunOutcome> recordCompletedRun({
    required GameId gameId,
    required Difficulty difficulty,
    required String puzzleId,
    required int score,
    required int stars,
    required int elapsedSeconds,
    required int hintsUsed,
    required bool isDaily,
    required bool isTriadStage,
    bool isChallenge = false,
    bool wonChallenge = false,
    bool pureDeduction = false,
    int sprintBestCombo = 0,
    double sprintAccuracy = 0.0,
    int sequenceFirstTry = 0,
    int sequenceTotal = 5,
    int echoShieldsRemaining = 0,
    int echoRoundsCleared = 0,
  }) async {
    final prevLevel = _progress.levelInfo.level;
    final rollback = StreakRules.isClockRolledBack(_progress, todayUtcKey);
    var updated = _progress;

    // 1. Update MathGrid legacy counters + unified game stats
    final key = PlayerProgress.gameKey(gameId, difficulty);
    final playedMap = Map<String, int>.from(updated.gamesPlayedByKey);
    playedMap[key] = (playedMap[key] ?? 0) + 1;

    final bestScoreGameMap = Map<String, int>.from(updated.bestScoreByGameKey);
    bestScoreGameMap[key] = max(bestScoreGameMap[key] ?? 0, score);

    final bestTimeGameMap = Map<String, int>.from(updated.bestTimeByGameKey);
    final prevGameTime = bestTimeGameMap[key];
    bestTimeGameMap[key] =
        prevGameTime == null ? elapsedSeconds : min(prevGameTime, elapsedSeconds);

    var practiceMap = Map<String, int>.from(updated.practiceSolvedByDifficulty);
    var bestScoreMap = Map<String, int>.from(updated.bestScoreByDifficulty);
    var bestTimeMap = Map<String, int>.from(updated.bestTimeByDifficulty);
    if (gameId == GameId.mathGrid && !isDaily) {
      final dKey = difficulty.name;
      practiceMap[dKey] = (practiceMap[dKey] ?? 0) + 1;
      bestScoreMap[dKey] = max(bestScoreMap[dKey] ?? 0, score);
      final prevTime = bestTimeMap[dKey];
      bestTimeMap[dKey] =
          prevTime == null ? elapsedSeconds : min(prevTime, elapsedSeconds);
    }

    // 2. Daily & Streak updates (both Daily MathGrid and Daily Triad advance
    // daily streak once per UTC day without double counting).
    var triadState = todayTriadState;
    var completedTriadNow = false;
    var completedTriadDates = Set<String>.from(updated.completedTriadDates);

    if (isDaily && !rollback) {
      final nextScores = Map<String, int>.from(triadState.stageScores);
      nextScores[gameId.storageKey] =
          max(nextScores[gameId.storageKey] ?? 0, score);
      triadState = triadState.copyWith(stageScores: nextScores);

      if (triadState.isTriadComplete(todayTriadStage2Game) &&
          !triadState.triadBonusAwarded) {
        triadState = triadState.copyWith(triadBonusAwarded: true);
        completedTriadNow = true;
        completedTriadDates.add(todayUtcKey);
      }

      // Daily MathGrid or completing the Daily Triad advances daily streak.
      if (gameId == GameId.mathGrid || completedTriadNow) {
        updated = StreakRules.recordDailyCompletion(
          progress: updated,
          todayUtcKey: todayUtcKey,
          score: 0, // totalScore updated consistently below
          incrementAdCounter: false,
        );
      }
    }

    // 3. Skill rating update (only affects this game's pillar, upward-friendly).
    final skills = Map<String, int>.from(updated.skillRatings);
    final pillarKey = gameId.pillar.key;
    final perfTarget = ProgressionRules.computeSkillTarget(
      difficulty: difficulty,
      stars: stars,
      hintsUsed: hintsUsed,
    );
    skills[pillarKey] =
        ProgressionRules.updateSkillRating(skills[pillarKey] ?? 0, perfTarget);

    // 4. XP & History
    final xpEarned = ProgressionRules.computeXpAward(
      difficulty: difficulty,
      stars: stars,
      isDaily: isDaily,
      isTriadCompletion: completedTriadNow,
      wonChallenge: wonChallenge,
    );

    final history = [
      RunHistoryEntry(
        gameId: gameId,
        difficulty: difficulty,
        score: score,
        stars: stars,
        elapsedSeconds: elapsedSeconds,
        isDaily: isDaily,
        utcDateKey: todayUtcKey,
      ),
      ...updated.recentRuns,
    ].take(15).toList();

    final activeDates = {...updated.activeUtcDates, todayUtcKey};
    final challengesCount =
        updated.challengesCompleted + (isChallenge ? 1 : 0);

    // Interstitial counter: never increment between intermediate Triad stages.
    final shouldCountTowardInterstitial =
        !updated.isAdFree && (!isTriadStage || completedTriadNow);

    updated = updated.copyWith(
      totalScore: updated.totalScore + score,
      practiceSolvedByDifficulty: practiceMap,
      bestScoreByDifficulty: bestScoreMap,
      bestTimeByDifficulty: bestTimeMap,
      gamesPlayedByKey: playedMap,
      bestScoreByGameKey: bestScoreGameMap,
      bestTimeByGameKey: bestTimeGameMap,
      skillRatings: skills,
      xp: updated.xp + xpEarned,
      activeUtcDates: activeDates,
      recentRuns: history,
      dailyTriadState: triadState,
      completedTriadDates: completedTriadDates,
      challengesCompleted: challengesCount,
      completedPuzzlesSinceAd: updated.isAdFree
          ? 0
          : (shouldCountTowardInterstitial
              ? updated.completedPuzzlesSinceAd + 1
              : updated.completedPuzzlesSinceAd),
    );

    // 5. Evaluate milestone unlocks
    final unlocked = Set<String>.from(updated.unlockedMilestones);
    final newlyUnlocked = <String>[];
    void unlock(String id, bool cond) {
      if (cond && !unlocked.contains(id)) {
        unlocked.add(id);
        newlyUnlocked.add(id);
      }
    }

    final streakNow = StreakRules.effectiveStreak(updated, todayUtcKey);
    unlock('first_spark', updated.totalRunsCompleted >= 1);
    unlock('all_rounder', updated.distinctGamesPlayed.length >= 4);
    unlock('triad_finisher', completedTriadDates.isNotEmpty);
    unlock('streak_3', updated.bestStreak >= 3 || streakNow >= 3);
    unlock('streak_7', updated.bestStreak >= 7 || streakNow >= 7);
    unlock('pure_deduction', gameId == GameId.mathGrid && pureDeduction);
    unlock('hard_grid_master',
        gameId == GameId.mathGrid && difficulty == Difficulty.hard);
    unlock('combo_runner',
        gameId == GameId.opsSprint && sprintBestCombo >= 12);
    unlock('precision_sprinter',
        gameId == GameId.opsSprint && sprintAccuracy >= 0.90 && score >= 160);
    unlock('rule_decoder',
        gameId == GameId.sequenceLab && sequenceFirstTry >= sequenceTotal);
    unlock('echo_savant',
        gameId == GameId.echoGrid && echoRoundsCleared >= 5 && echoShieldsRemaining == 3);
    unlock('friendly_rival', isChallenge);

    updated = updated.copyWith(unlockedMilestones: unlocked);

    _progress = updated;
    await storage.saveProgress(_progress);
    notifyListeners();

    unawaited(
      analytics.logPuzzleComplete(
        gameId: gameId.storageKey,
        puzzleId: puzzleId,
        solveTimeSeconds: elapsedSeconds,
        hintsUsed: hintsUsed,
        difficulty: difficulty.name,
        score: score,
        stars: stars,
      ),
    );
    if (completedTriadNow) {
      unawaited(
        analytics.logTriadComplete(
          dateKey: todayUtcKey,
          totalScore: triadState.totalTriadScore,
          streak: streakNow,
        ),
      );
    }
    if (isChallenge) {
      unawaited(
        analytics.logChallengeCompleted(
          gameId: gameId.storageKey,
          difficulty: difficulty.name,
          won: wonChallenge,
        ),
      );
    }

    final lvlInfo = _progress.levelInfo;
    final outcome = GameRunOutcome(
      score: score,
      stars: stars,
      xpEarned: xpEarned,
      leveledUp: lvlInfo.level > prevLevel,
      newLevel: lvlInfo.level,
      newRankTitle: lvlInfo.rankTitle,
      unlockedMilestones: newlyUnlocked,
      completedTriadNow: completedTriadNow,
      streak: streakNow,
      clockRollbackBlocked: rollback,
    );
    _lastRunOutcome = outcome;
    return outcome;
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
