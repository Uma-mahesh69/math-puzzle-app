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

      // User sets clock backwards to 2026-11-27.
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

      // Failed / offline ad -> hint denied.
      ads.nextRewardedSucceeds = false;
      expect(
        await ctrl.requestHint(puzzleId: 'daily:2026-11-27', hintNumber: 1),
        isFalse,
      );
      expect(ads.rewardedCalls, equals(1));

      // Successful ad -> hint granted.
      ads.nextRewardedSucceeds = true;
      expect(
        await ctrl.requestHint(puzzleId: 'daily:2026-11-27', hintNumber: 2),
        isTrue,
      );
      expect(ads.rewardedCalls, equals(2));

      // Purchase ad-free -> unlimited instant hints with 0 additional ad calls.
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

      // 3rd completion -> shows interstitial and resets counter.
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
      // Fresh empty local storage, but Google Play account owns entitlement.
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
