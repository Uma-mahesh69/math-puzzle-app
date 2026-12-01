import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mathgrid_daily/app.dart';
import 'package:mathgrid_daily/config/app_config.dart';
import 'package:mathgrid_daily/controllers/game_controller.dart';
import 'package:mathgrid_daily/models/player_progress.dart';
import 'package:mathgrid_daily/screens/echo_grid_screen.dart';
import 'package:mathgrid_daily/screens/ops_sprint_screen.dart';
import 'package:mathgrid_daily/screens/puzzle_screen.dart';
import 'package:mathgrid_daily/screens/sequence_lab_screen.dart';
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
  testWidgets('onboarding completes and transitions to MindForge Today hub',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(onboardingCompleted: false),
    );

    await tester.pumpWidget(MathGridApp(controller: ctrl!));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Four Mind Games, One Club'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('MindForge'), findsOneWidget);
    expect(find.text('Start Daily Triad'), findsOneWidget);
  });

  testWidgets('bottom tabs navigate cleanly across Today, Games, and Progress',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );

    await tester.pumpWidget(MathGridApp(controller: ctrl!));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Start Daily Triad'), findsOneWidget);

    await tester.tap(find.text('Games'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Game Library'), findsOneWidget);
    expect(find.text('MathGrid'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Echo Grid'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('games_list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Echo Grid'), findsWidgets);

    await tester.tap(find.text('Progress'));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('4-Skill Mastery'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Milestones (0/12)'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('progress_list')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Milestones (0/12)'), findsOneWidget);
  });

  testWidgets('solves Daily MathGrid end-to-end and updates streak',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    final puzzle = ctrl!.getTodayDailyPuzzle();

    await tester.pumpWidget(MathGridApp(controller: ctrl));
    await tester.pump(const Duration(milliseconds: 300));

    // Tap Stage 3 (MathGrid) inside Today's Daily Triad Hero card.
    final mathGridRow = find.textContaining('3. MathGrid');
    await tester.ensureVisible(mathGridRow);
    await tester.tap(mathGridRow);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Check'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Fill all blank tiles before checking your solution.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));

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

    expect(find.text('Daily #1 · MathGrid'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(ctrl.effectiveStreak, equals(1));
  });

  testWidgets('Sequence Lab plays all 5 puzzles, reveals rule insights, and awards XP',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    const seed = 777123;
    final set = SequenceLabEngine.generateSet(
      difficulty: Difficulty.easy,
      seed: seed,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SequenceLabScreen(
          controller: ctrl!,
          difficulty: Difficulty.easy,
          seed: seed,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    for (var i = 0; i < set.length; i++) {
      final p = set[i];
      await tester.tap(find.text('${p.answer}').last);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Pattern Cracked!'), findsOneWidget);
      expect(find.text(p.ruleSummary), findsOneWidget);

      final nextLabel = i + 1 < set.length ? 'Next Puzzle' : 'View Results';
      await tester.tap(find.text(nextLabel));
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.text('Sequence Lab Complete!'), findsOneWidget);
    expect(ctrl.progress.xp, greaterThan(0));
    expect(ctrl.progress.skillFor(SkillPillar.patterns), greaterThan(0));
  });

  testWidgets('Ops Sprint handles taps and completes countdown cleanly',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    const seed = 99911;
    final deck = OpsSprintEngine.generateDeck(
      difficulty: Difficulty.easy,
      seed: seed,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: OpsSprintScreen(
          controller: ctrl!,
          difficulty: Difficulty.easy,
          seed: seed,
          durationSeconds: 3,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    // Answer the first question accurately.
    await tester.tap(find.text(deck[0].correctAnswer).last);
    await tester.pump(const Duration(milliseconds: 350));

    // Let remaining 3s timer finish.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Ops Sprint Complete!'), findsOneWidget);
    expect(ctrl.progress.skillFor(SkillPillar.speed), greaterThan(0));
  });

  testWidgets('Echo Grid runs study -> recall -> completion without errors',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    const seed = 55533;
    final rounds = EchoGridEngine.generateRun(
      difficulty: Difficulty.easy,
      seed: seed,
      rounds: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EchoGridScreen(
          controller: ctrl!,
          difficulty: Difficulty.easy,
          seed: seed,
        ),
      ),
    );

    for (final round in rounds) {
      await tester.pump(Duration(milliseconds: round.studyMillis + 100));
      for (final (r, c) in round.targets) {
        await tester.tap(
          find.bySemanticsLabel('Tile row ${r + 1} column ${c + 1}'),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pump(const Duration(milliseconds: 350));
    }

    expect(find.text('Echo Grid Complete!'), findsOneWidget);
    expect(ctrl.progress.unlockedMilestones, contains('echo_savant'));
  });

  testWidgets('Offline Friend Duel dialog decodes Challenge Code and launches game',
      (tester) async {
    final ctrl = await tester.runAsync(
      () => _makeController(utcNow: DateTime.utc(2026, 11, 27, 10)),
    );
    final code = ChallengeCodec.encode(
      gameId: GameId.sequenceLab,
      difficulty: Difficulty.easy,
      seed: 123456,
      challengerScore: 410,
    );

    await tester.pumpWidget(MathGridApp(controller: ctrl!));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.ensureVisible(find.text('Offline Friend Duel'));
    await tester.tap(find.text('Offline Friend Duel'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField), code);
    await tester.tap(find.text('Play Duel'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Sequence Lab · Easy'), findsOneWidget);
  });

  testWidgets('Settings toggles sound/haptics and restores purchase',
      (tester) async {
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
    'AppHub & Hard 5x5 grid render cleanly on 320x568 and 800x1280 with 1.6x text scale',
    (tester) async {
      final ctrl = await tester.runAsync(() => _makeController());

      for (final size in const [Size(320, 568), Size(800, 1280)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        // Hub screens
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: const TextScaler.linear(1.6),
            ),
            child: MathGridApp(controller: ctrl!),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);

        // Hard 5x5 MathGrid
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: size,
                textScaler: const TextScaler.linear(1.6),
              ),
              child: PuzzleScreen(
                controller: ctrl,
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
