import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../screens/echo_grid_screen.dart';
import '../screens/ops_sprint_screen.dart';
import '../screens/puzzle_screen.dart';
import '../screens/sequence_lab_screen.dart';

class GameLauncher {
  const GameLauncher._();

  static Future<void> launchGame(
    BuildContext context, {
    required GameController controller,
    required GameId gameId,
    required Difficulty difficulty,
    bool isDaily = false,
    bool isTriadStage = false,
    bool yesterdayReadOnly = false,
    int? customSeed,
    int? challengeTargetScore,
  }) async {
    if (!context.mounted) return;
    final navigator = Navigator.of(context);

    Widget screenFor(GameId targetGame, {required bool asTriad}) {
      final seed = (targetGame == gameId ? customSeed : null) ??
          (isDaily
              ? controller.dailySeedFor(targetGame)
              : controller.nextPracticeSeed());
      final diff = isDaily && targetGame == GameId.mathGrid
          ? controller.todayDifficulty
          : (isDaily ? Difficulty.medium : difficulty);

      VoidCallback? continueTriad;
      if (asTriad) {
        continueTriad = () {
          final next = controller.nextPendingTriadStage;
          if (next != null && navigator.mounted) {
            navigator.push(
              MaterialPageRoute<void>(
                builder: (_) => screenFor(next, asTriad: true),
              ),
            );
          }
        };
      }

      switch (targetGame) {
        case GameId.mathGrid:
          return PuzzleScreen(
            controller: controller,
            mode: yesterdayReadOnly
                ? PuzzleLaunchMode.yesterdayReadOnly
                : (isDaily
                    ? PuzzleLaunchMode.daily
                    : PuzzleLaunchMode.practice),
            practiceDifficulty: diff,
            practiceSeed: targetGame == gameId ? customSeed : null,
            partOfTriad: asTriad,
            challengeTargetScore:
                targetGame == gameId ? challengeTargetScore : null,
            onContinueTriad: continueTriad,
          );
        case GameId.opsSprint:
          return OpsSprintScreen(
            controller: controller,
            difficulty: diff,
            seed: seed,
            isDaily: isDaily,
            partOfTriad: asTriad,
            durationSeconds: asTriad ? 45 : 60,
            challengeTargetScore:
                targetGame == gameId ? challengeTargetScore : null,
            onContinueTriad: continueTriad,
          );
        case GameId.sequenceLab:
          return SequenceLabScreen(
            controller: controller,
            difficulty: diff,
            seed: seed,
            isDaily: isDaily,
            partOfTriad: asTriad,
            challengeTargetScore:
                targetGame == gameId ? challengeTargetScore : null,
            onContinueTriad: continueTriad,
          );
        case GameId.echoGrid:
          return EchoGridScreen(
            controller: controller,
            difficulty: diff,
            seed: seed,
            isDaily: isDaily,
            partOfTriad: asTriad,
            challengeTargetScore:
                targetGame == gameId ? challengeTargetScore : null,
            onContinueTriad: continueTriad,
          );
      }
    }

    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => screenFor(gameId, asTriad: isTriadStage),
      ),
    );
  }

  static Future<void> launchChallengeCode(
    BuildContext context, {
    required GameController controller,
    required ChallengePayload payload,
  }) {
    return launchGame(
      context,
      controller: controller,
      gameId: payload.gameId,
      difficulty: payload.difficulty,
      customSeed: payload.seed,
      challengeTargetScore: payload.challengerScore,
    );
  }
}
