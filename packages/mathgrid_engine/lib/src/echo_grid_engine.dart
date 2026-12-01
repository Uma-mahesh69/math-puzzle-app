import 'dart:math';

import 'models.dart';
import 'prng.dart';

enum EchoRoundKind {
  pattern('Pattern Recall', 'Memorize the lit tiles, then tap them back.'),
  ordered('Order Recall', 'Memorize 1 → N, then tap them in ascending order.');

  const EchoRoundKind(this.label, this.instruction);

  final String label;
  final String instruction;
}

class EchoGridRound {
  const EchoGridRound({
    required this.roundNumber,
    required this.gridSize,
    required this.kind,
    required this.targets,
    required this.studyMillis,
  });

  final int roundNumber;
  final int gridSize;
  final EchoRoundKind kind;

  /// Ordered `(row, col)` coordinates. Order matters when [kind] is
  /// [EchoRoundKind.ordered].
  final List<(int, int)> targets;
  final int studyMillis;
}

class EchoGridEngine {
  const EchoGridEngine._();

  static List<EchoGridRound> generateRun({
    required Difficulty difficulty,
    required int seed,
    int rounds = 5,
  }) {
    final rng = SeededRng(seed);
    final result = <EchoGridRound>[];

    for (var i = 0; i < rounds; i++) {
      final gridSize = switch (difficulty) {
        Difficulty.easy => i < 3 ? 3 : 4,
        Difficulty.medium => 4,
        Difficulty.hard => i < 2 ? 4 : 5,
      };

      final targetCount = switch (difficulty) {
        Difficulty.easy => 3 + (i ~/ 2), // 3, 3, 4, 4, 5
        Difficulty.medium => 4 + i, // 4, 5, 6, 7, 8
        Difficulty.hard => 5 + i, // 5, 6, 7, 8, 9
      }.clamp(3, gridSize * gridSize - 1);

      final kind = switch (difficulty) {
        Difficulty.easy => i >= 3 ? EchoRoundKind.ordered : EchoRoundKind.pattern,
        Difficulty.medium => i.isEven ? EchoRoundKind.pattern : EchoRoundKind.ordered,
        Difficulty.hard => i == 0 ? EchoRoundKind.pattern : EchoRoundKind.ordered,
      };

      final studyMillis = switch (difficulty) {
        Difficulty.easy => 2200 - i * 100,
        Difficulty.medium => 1900 - i * 80,
        Difficulty.hard => 1650 - i * 60,
      };

      final coords = <(int, int)>[
        for (var r = 0; r < gridSize; r++)
          for (var c = 0; c < gridSize; c++) (r, c),
      ];
      rng.shuffle(coords);

      result.add(
        EchoGridRound(
          roundNumber: i + 1,
          gridSize: gridSize,
          kind: kind,
          targets: coords.take(targetCount).toList(),
          studyMillis: max(1200, studyMillis),
        ),
      );
    }

    return result;
  }

  static int calculateScore({
    required Difficulty difficulty,
    required int roundsCleared,
    required int shieldsRemaining,
    required int hintsUsed,
    required int elapsedSeconds,
  }) {
    final roundPoints = switch (difficulty) {
      Difficulty.easy => 75,
      Difficulty.medium => 100,
      Difficulty.hard => 130,
    };
    final shieldBonus = shieldsRemaining * 35;
    final speedBonus = elapsedSeconds < 90 ? ((90 - elapsedSeconds) * 70 ~/ 90) : 0;
    final raw =
        roundsCleared * roundPoints + shieldBonus + speedBonus - hintsUsed * 25;
    return max(40, raw);
  }

  static int calculateStars({
    required int roundsCleared,
    required int totalRounds,
    required int shieldsRemaining,
    required int hintsUsed,
  }) {
    if (roundsCleared == totalRounds && shieldsRemaining == 3 && hintsUsed == 0) {
      return 3;
    }
    if (roundsCleared >= totalRounds - 1 && shieldsRemaining >= 1) {
      return 2;
    }
    return 1;
  }
}
