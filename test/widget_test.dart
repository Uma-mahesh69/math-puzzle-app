import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathgrid_daily/app.dart';
import 'package:mathgrid_daily/config/app_config.dart';
import 'package:mathgrid_daily/controllers/game_controller.dart';
import 'package:mathgrid_daily/models/player_progress.dart';
import 'package:mathgrid_daily/screens/puzzle_screen.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import 'fakes.dart';

Future<GameController> _makeController({
  bool onboardingCompleted = true,
  DateTime? utcNow,
}) async {
  final storage = InMemoryStorageService(
    PlayerProgress.initial().copyWith(onboardingCompleted: onboardingCompleted),
  );
  final ctrl = GameController(
    config: AppConfig.defaults(),
    storage: storage,
    ads: FakeAdsService(),
    consent: FakeConsentService(),
    billing: FakeBillingService(),
    analytics: FakeAnalyticsService(),
    clock: () => utcNow ?? DateTime.utc(2026, 11, 27, 14),
  );
  await ctrl.init();
  return ctrl;
}

void main() {
  testWidgets('onboarding completes and transitions to Home screen', (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(onboardingCompleted: false),
    );

    await tester.pumpWidget(MathGridApp(controller: ctrl!));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Intersecting Equations'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('MathGrid Daily'), findsOneWidget);
    expect(find.text('Play Daily #1'), findsOneWidget);
  });

  testWidgets('solves Daily puzzle end-to-end and updates streak', (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    final puzzle = ctrl!.getTodayDailyPuzzle();

    await tester.pumpWidget(MathGridApp(controller: ctrl));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Play Daily #1'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Tapping Check before filling cells shows incomplete prompt.
    await tester.tap(find.text('Check'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Fill all blank tiles before checking your solution.'),
      findsOneWidget,
    );
    // Let the floating snackbar finish dismissing before tapping keypad.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));

    // Fill every blank cell by tapping it and entering its solution digit.
    for (var r = 0; r < puzzle.size; r++) {
      for (var c = 0; c < puzzle.size; c++) {
        if (puzzle.isGiven(r, c)) continue;
        final cellFinder = find.bySemanticsLabel(
          RegExp('Row ${r + 1} column ${c + 1},'),
        );
        await tester.ensureVisible(cellFinder);
        await tester.tap(cellFinder);
        await tester.pump(const Duration(milliseconds: 50));

        final digit = puzzle.solution[r][c].toString();
        await tester.tap(find.byKey(Key('keypad_$digit')));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.tap(find.text('Check'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Daily #1 Solved!'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(ctrl.effectiveStreak, equals(1));
  });

  testWidgets('wrong entries show errors only on Check (not live)', (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    final puzzle = ctrl!.getTodayDailyPuzzle();

    await tester.pumpWidget(MathGridApp(controller: ctrl));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Play Daily #1'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    var enteredWrong = false;
    for (var r = 0; r < puzzle.size; r++) {
      for (var c = 0; c < puzzle.size; c++) {
        if (puzzle.isGiven(r, c)) continue;
        final cellFinder = find.bySemanticsLabel(
          RegExp('Row ${r + 1} column ${c + 1},'),
        );
        await tester.ensureVisible(cellFinder);
        await tester.tap(cellFinder);
        await tester.pump(const Duration(milliseconds: 50));

        final correct = puzzle.solution[r][c];
        final digit = enteredWrong ? correct : (correct + 1) % 10;
        enteredWrong = true;
        await tester.tap(find.byKey(Key('keypad_$digit')));
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    // Before Check: no error icon shown.
    expect(find.byIcon(Icons.close), findsNothing);

    await tester.tap(find.text('Check'));
    await tester.pump(const Duration(milliseconds: 200));

    // After Check: error badge is shown.
    expect(find.byIcon(Icons.close), findsWidgets);
  });

  testWidgets('Settings toggles sound/haptics and restores purchase', (tester) async {
    final storage = InMemoryStorageService(
      PlayerProgress.initial().copyWith(onboardingCompleted: true),
    );
    final billing = FakeBillingService()..hasPlayEntitlement = true;
    final ctrl = await tester.runAsync(() async {
      final c = GameController(
        config: AppConfig.defaults(),
        storage: storage,
        ads: FakeAdsService(),
        consent: FakeConsentService(),
        billing: billing,
        analytics: FakeAnalyticsService(),
      );
      await c.init();
      return c;
    });

    await tester.pumpWidget(MathGridApp(controller: ctrl!));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Restore Purchases'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);

    await tester.tap(find.text('Sound Effects'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(ctrl.progress.soundEnabled, isFalse);

    await tester.tap(find.text('Restore Purchases'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(ctrl.progress.isAdFree, isTrue);
  });

  testWidgets(
    'Hard 5x5 grid renders cleanly on small 320x568 and large 800x1280 screens with 1.6x text scale',
    (tester) async {
      final ctrl = await tester.runAsync(() => _makeController());

      for (final size in const [Size(320, 568), Size(800, 1280)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: const TextScaler.linear(1.6),
              ),
              child: PuzzleScreen(
                controller: ctrl!,
                mode: PuzzleLaunchMode.practice,
                practiceDifficulty: Difficulty.hard,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );
}
