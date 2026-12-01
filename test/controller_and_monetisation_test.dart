import 'package:flutter_test/flutter_test.dart';
import 'package:mathgrid_daily/config/app_config.dart';
import 'package:mathgrid_daily/controllers/game_controller.dart';
import 'package:mathgrid_daily/models/player_progress.dart';
import 'package:mathgrid_daily/services/storage_service.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import 'fakes.dart';

void main() {
  group('StreakRules & clock edge cases', () {
    test('increments streak on consecutive UTC days and resets on missed day', () {
      var progress = PlayerProgress.initial();
      progress = StreakRules.syncDate(progress, '2026-11-27');
      progress = StreakRules.recordDailyCompletion(
        progress: progress,
        todayUtcKey: '2026-11-27',
        score: 200,
      );
      expect(progress.currentStreak, equals(1));
      expect(progress.bestStreak, equals(1));

      progress = StreakRules.syncDate(progress, '2026-11-28');
      progress = StreakRules.recordDailyCompletion(
        progress: progress,
        todayUtcKey: '2026-11-28',
        score: 250,
      );
      expect(progress.currentStreak, equals(2));
      expect(progress.bestStreak, equals(2));

      // Skip 2026-11-29 -> arrive on 2026-11-30
      progress = StreakRules.syncDate(progress, '2026-11-30');
      expect(StreakRules.effectiveStreak(progress, '2026-11-30'), equals(0));
      progress = StreakRules.recordDailyCompletion(
        progress: progress,
        todayUtcKey: '2026-11-30',
        score: 300,
      );
      expect(progress.currentStreak, equals(1));
      expect(progress.bestStreak, equals(2));
    });

    test('blocks streak inflation when device clock is set backwards', () {
      var progress = PlayerProgress.initial();
      progress = StreakRules.syncDate(progress, '2026-11-28');
      progress = StreakRules.recordDailyCompletion(
        progress: progress,
        todayUtcKey: '2026-11-28',
        score: 200,
      );
      expect(progress.currentStreak, equals(1));

      final rolledBack = StreakRules.syncDate(progress, '2026-11-27');
      expect(rolledBack.maxUtcDateSeen, equals('2026-11-28'));

      final afterTamper = StreakRules.recordDailyCompletion(
        progress: rolledBack,
        todayUtcKey: '2026-11-27',
        score: 200,
      );
      expect(afterTamper.currentStreak, equals(1));
      expect(afterTamper.bestStreak, equals(1));
      expect(afterTamper.completedDailyDates, equals({'2026-11-28'}));
    });
  });

  group('v1 -> v2 migration, Daily Triad, XP, Skills & Milestones', () {
    test('migrates legacy v1 JSON cleanly without losing streaks or Pro', () {
      final legacyJson = <String, dynamic>{
        'onboardingCompleted': true,
        'soundEnabled': false,
        'hapticsEnabled': true,
        'themeModeIndex': 2,
        'isAdFree': true,
        'currentStreak': 5,
        'bestStreak': 7,
        'lastDailyCompletedUtcDate': '2026-11-29',
        'maxUtcDateSeen': '2026-11-29',
        'completedDailyDates': ['2026-11-28', '2026-11-29'],
        'totalScore': 1420,
        'practiceSolvedByDifficulty': {'easy': 3, 'medium': 2},
        'bestScoreByDifficulty': {'easy': 220, 'medium': 340},
        'bestTimeByDifficulty': {'easy': 35, 'medium': 92},
        'completedPuzzlesSinceAd': 0,
      };
      final migrated = PlayerProgress.fromJson(legacyJson);
      expect(migrated.isAdFree, isTrue);
      expect(migrated.bestStreak, equals(7));
      expect(migrated.totalPlayedForGame(GameId.mathGrid), equals(5));
      expect(migrated.bestScoreForGame(GameId.mathGrid), equals(340));
      expect(migrated.skillFor(SkillPillar.logic), greaterThan(0));
      expect(migrated.xp, greaterThan(0));
    });

    test('completing all 3 Daily Triad stages awards bonus XP, milestones & streak',
        () async {
      final storage = InMemoryStorageService();
      final ads = FakeAdsService();
      final analytics = FakeAnalyticsService();
      final ctrl = GameController(
        config: AppConfig.defaults(),
        storage: storage,
        ads: ads,
        consent: FakeConsentService(),
        billing: FakeBillingService(),
        analytics: analytics,
        clock: () => DateTime.utc(2026, 11, 27, 12), // Day #1 -> EchoGrid Stage 2
      );
      await ctrl.init();
      await Future<void>.delayed(Duration.zero);

      expect(ctrl.todayTriadStage2Game, equals(GameId.echoGrid));
      expect(ctrl.isTodayTriadComplete, isFalse);

      // Stage 1: Ops Sprint (intermediate Triad stage should NOT increment ad cap)
      final o1 = await ctrl.recordCompletedRun(
        gameId: GameId.opsSprint,
        difficulty: Difficulty.medium,
        puzzleId: 'daily:ops_sprint:2026-11-27',
        score: 310,
        stars: 3,
        elapsedSeconds: 45,
        hintsUsed: 0,
        isDaily: true,
        isTriadStage: true,
        sprintBestCombo: 12,
        sprintAccuracy: 0.94,
      );
      expect(o1.completedTriadNow, isFalse);
      expect(o1.unlockedMilestones, contains('first_spark'));
      expect(o1.unlockedMilestones, contains('combo_runner'));
      expect(o1.unlockedMilestones, contains('precision_sprinter'));
      expect(ctrl.progress.completedPuzzlesSinceAd, equals(0));
      expect(ctrl.progress.skillFor(SkillPillar.speed), greaterThan(0));
      expect(ctrl.progress.skillFor(SkillPillar.memory), equals(0));

      // Stage 2: Echo Grid
      final o2 = await ctrl.recordCompletedRun(
        gameId: GameId.echoGrid,
        difficulty: Difficulty.medium,
        puzzleId: 'daily:echo_grid:2026-11-27',
        score: 580,
        stars: 3,
        elapsedSeconds: 50,
        hintsUsed: 0,
        isDaily: true,
        isTriadStage: true,
        echoRoundsCleared: 5,
        echoShieldsRemaining: 3,
      );
      expect(o2.completedTriadNow, isFalse);
      expect(o2.unlockedMilestones, contains('echo_savant'));
      expect(ctrl.progress.completedPuzzlesSinceAd, equals(0));

      // Stage 3: MathGrid -> completes Daily Triad!
      final o3 = await ctrl.recordCompletedRun(
        gameId: GameId.mathGrid,
        difficulty: ctrl.todayDifficulty,
        puzzleId: 'daily:2026-11-27',
        score: 240,
        stars: 3,
        elapsedSeconds: 55,
        hintsUsed: 0,
        isDaily: true,
        isTriadStage: true,
        pureDeduction: true,
      );
      expect(o3.completedTriadNow, isTrue);
      expect(ctrl.isTodayTriadComplete, isTrue);
      expect(ctrl.effectiveStreak, equals(1));
      expect(o3.unlockedMilestones, contains('triad_finisher'));
      expect(o3.unlockedMilestones, contains('pure_deduction'));
      expect(o3.xpEarned, greaterThanOrEqualTo(200));
      expect(ctrl.progress.completedPuzzlesSinceAd, equals(1));
      expect(analytics.events.any((e) => e.$1 == 'triad_complete'), isTrue);
    });
  });

  group('GameController monetisation, ads, billing & restore', () {
    test('rewarded hint requires ad completion when free, skips ad when Pro', () async {
      final storage = InMemoryStorageService();
      final ads = FakeAdsService();
      final billing = FakeBillingService();
      final analytics = FakeAnalyticsService();

      final ctrl = GameController(
        config: AppConfig.defaults(),
        storage: storage,
        ads: ads,
        consent: FakeConsentService(),
        billing: billing,
        analytics: analytics,
        clock: () => DateTime.utc(2026, 11, 27, 12),
      );
      await ctrl.init();
      await Future<void>.delayed(Duration.zero);

      ads.nextRewardedSucceeds = false;
      expect(
        await ctrl.requestHint(puzzleId: 'daily:2026-11-27', hintNumber: 1),
        isFalse,
      );
      expect(ads.rewardedCalls, equals(1));

      ads.nextRewardedSucceeds = true;
      expect(
        await ctrl.requestHint(puzzleId: 'daily:2026-11-27', hintNumber: 2),
        isTrue,
      );
      expect(ads.rewardedCalls, equals(2));

      await ctrl.purchaseRemoveAds();
      await Future<void>.delayed(Duration.zero);
      expect(ctrl.progress.isAdFree, isTrue);
      expect(ads.disposed, isTrue);
      expect(
        await ctrl.requestHint(puzzleId: 'daily:2026-11-27', hintNumber: 3),
        isTrue,
      );
      expect(ads.rewardedCalls, equals(2));
    });

    test('interstitial frequency cap triggers every 3rd completion only', () async {
      final storage = InMemoryStorageService();
      final ads = FakeAdsService();
      final ctrl = GameController(
        config: AppConfig.defaults(),
        storage: storage,
        ads: ads,
        consent: FakeConsentService(),
        billing: FakeBillingService(),
        analytics: FakeAnalyticsService(),
        clock: () => DateTime.utc(2026, 11, 27, 12),
      );
      await ctrl.init();
      await Future<void>.delayed(Duration.zero);

      final p1 = ctrl.createPracticePuzzle(Difficulty.easy);
      await ctrl.completePracticePuzzle(
        puzzle: p1,
        hintedCells: {},
        elapsedSeconds: 40,
        mistakes: 0,
      );
      expect(await ctrl.maybeShowInterstitialAfterCompletion(), isFalse);
      expect(ads.interstitialCalls, equals(0));

      await ctrl.completePracticePuzzle(
        puzzle: p1,
        hintedCells: {},
        elapsedSeconds: 40,
        mistakes: 0,
      );
      expect(await ctrl.maybeShowInterstitialAfterCompletion(), isFalse);
      expect(ads.interstitialCalls, equals(0));

      await ctrl.completePracticePuzzle(
        puzzle: p1,
        hintedCells: {},
        elapsedSeconds: 40,
        mistakes: 0,
      );
      expect(await ctrl.maybeShowInterstitialAfterCompletion(), isTrue);
      expect(ads.interstitialCalls, equals(1));
      expect(ctrl.progress.completedPuzzlesSinceAd, equals(0));
    });

    test('restores ad-removal purchase on simulated fresh install', () async {
      final freshStorage = InMemoryStorageService();
      final billing = FakeBillingService()..hasPlayEntitlement = true;
      final analytics = FakeAnalyticsService();

      final ctrl = GameController(
        config: AppConfig.defaults(),
        storage: freshStorage,
        ads: FakeAdsService(),
        consent: FakeConsentService(),
        billing: billing,
        analytics: analytics,
      );
      await ctrl.init();
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(ctrl.progress.isAdFree, isTrue);
      expect(freshStorage.progress.isAdFree, isTrue);
      expect(
        analytics.events.any((e) => e.$1 == 'purchase_restored'),
        isTrue,
      );
    });
  });
}
