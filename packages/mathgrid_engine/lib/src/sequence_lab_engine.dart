import 'dart:math';

import 'models.dart';
import 'prng.dart';

enum SequenceFamily {
  arithmetic('Arithmetic Step'),
  geometric('Geometric Growth'),
  affine('Multiply & Shift'),
  secondOrder('Growing Differences'),
  alternating('Alternating Pattern'),
  fibonacciShift('Sum of Previous Two'),
  squareOffset('Square Pattern');

  const SequenceFamily(this.label);

  final String label;
}

class SequencePuzzle {
  const SequencePuzzle({
    required this.index,
    required this.family,
    required this.terms,
    required this.missingIndex,
    required this.answer,
    required this.options,
    required this.correctIndex,
    required this.ruleClue,
    required this.ruleSummary,
  });

  final int index;
  final SequenceFamily family;

  /// Length 5–6 list where `terms[missingIndex]` is `null` (shown as `?`).
  final List<int?> terms;
  final int missingIndex;
  final int answer;
  final List<int> options;
  final int correctIndex;
  final String ruleClue;
  final String ruleSummary;
}

class SequenceLabEngine {
  const SequenceLabEngine._();

  static List<SequencePuzzle> generateSet({
    required Difficulty difficulty,
    required int seed,
    int count = 5,
  }) {
    final rng = SeededRng(seed);
    final allowedFamilies = switch (difficulty) {
      Difficulty.easy => const [
          SequenceFamily.arithmetic,
          SequenceFamily.geometric,
          SequenceFamily.secondOrder,
          SequenceFamily.alternating,
        ],
      Difficulty.medium => const [
          SequenceFamily.arithmetic,
          SequenceFamily.geometric,
          SequenceFamily.affine,
          SequenceFamily.secondOrder,
          SequenceFamily.alternating,
          SequenceFamily.fibonacciShift,
        ],
      Difficulty.hard => SequenceFamily.values,
    };

    // Ensure variety across a 5-puzzle set by shuffling family pool first.
    final pool = List<SequenceFamily>.from(allowedFamilies);
    rng.shuffle(pool);

    final puzzles = <SequencePuzzle>[];
    for (var i = 0; i < count; i++) {
      final family = pool[i % pool.length];
      puzzles.add(
        _generateSingle(
          index: i,
          difficulty: difficulty,
          family: family,
          rng: rng,
        ),
      );
    }
    return puzzles;
  }

  static SequencePuzzle _generateSingle({
    required int index,
    required Difficulty difficulty,
    required SequenceFamily family,
    required SeededRng rng,
  }) {
    late List<int> full;
    late String clue;
    late String summary;
    final distractors = <int>[];

    switch (family) {
      case SequenceFamily.arithmetic:
        final step = (rng.nextInt(11) + 3) *
            (difficulty != Difficulty.easy && rng.nextInt(3) == 0 ? -1 : 1);
        final start = step < 0 ? 50 + rng.nextInt(40) : 2 + rng.nextInt(25);
        full = [for (var i = 0; i < 6; i++) start + i * step];
        final sign = step >= 0 ? '+$step' : '$step';
        clue = 'Check the constant difference between neighboring numbers.';
        summary = 'Rule: Each term adds $sign';
        distractors.addAll([
          full.last + step,
          full.last + (step > 0 ? 1 : -1),
          full.last - step,
        ]);

      case SequenceFamily.geometric:
        final ratio = difficulty == Difficulty.easy ? 2 : (rng.nextInt(2) + 2);
        final start = 1 + rng.nextInt(4);
        full = [start];
        for (var i = 1; i < 6; i++) {
          full.add(full.last * ratio);
        }
        clue = 'Each term scales by a constant multiplier.';
        summary = 'Rule: Multiply previous term by ×$ratio';
        final prevDiff = full[4] - full[3];
        distractors.addAll([
          full[4] + prevDiff, // arithmetic trap!
          full[4] * (ratio + 1),
          full[5] + ratio,
        ]);

      case SequenceFamily.affine:
        final mul = 2;
        final offset = (rng.nextInt(5) + 1) * (rng.nextInt(2) == 0 ? 1 : -1);
        final start = offset < 0 ? 4 + rng.nextInt(4) : 1 + rng.nextInt(4);
        full = [start];
        for (var i = 1; i < 6; i++) {
          full.add(full.last * mul + offset);
        }
        final opText = offset >= 0 ? '+ $offset' : '− ${offset.abs()}';
        clue = 'Try multiplying each term by 2, then adjusting by a constant.';
        summary = 'Rule: ×$mul $opText from the previous term';
        distractors.addAll([
          full[4] * mul,
          full[4] * mul - offset,
          full[5] + offset.abs() + 2,
        ]);

      case SequenceFamily.secondOrder:
        final start = 2 + rng.nextInt(10);
        final firstDiff = 2 + rng.nextInt(4);
        final diffStep = 2 + rng.nextInt(difficulty == Difficulty.easy ? 2 : 4);
        full = [start];
        var d = firstDiff;
        for (var i = 1; i < 6; i++) {
          full.add(full.last + d);
          d += diffStep;
        }
        clue = 'Write down the gaps between consecutive terms—they form a pattern.';
        summary = 'Rule: Differences start at +$firstDiff and increase by +$diffStep';
        final lastGap = full[4] - full[3];
        distractors.addAll([
          full[4] + lastGap, // forgetting increment
          full[5] + diffStep,
          full[5] - 2,
        ]);

      case SequenceFamily.alternating:
        final addA = 3 + rng.nextInt(6);
        final useMul = difficulty != Difficulty.easy && rng.nextInt(2) == 0;
        final stepB = useMul ? 2 : -(1 + rng.nextInt(3));
        final start = 4 + rng.nextInt(10);
        full = [start];
        for (var i = 1; i < 6; i++) {
          if (i.isOdd) {
            full.add(full.last + addA);
          } else {
            full.add(useMul ? full.last * stepB : full.last + stepB);
          }
        }
        final bText = useMul ? '×$stepB' : '$stepB';
        clue = 'Two different operations alternate every other step.';
        summary = 'Rule: Alternate +$addA, then $bText';
        distractors.addAll([
          full[4] + addA,
          useMul ? full[4] * stepB : full[4] - stepB,
          full[5] + 3,
        ]);

      case SequenceFamily.fibonacciShift:
        final a = 1 + rng.nextInt(4);
        final b = 2 + rng.nextInt(5);
        final shift = difficulty == Difficulty.hard ? (rng.nextInt(3) + 1) : 0;
        full = [a, b];
        for (var i = 2; i < 6; i++) {
          full.add(full[i - 1] + full[i - 2] + shift);
        }
        clue = 'Combine the previous two terms together.';
        summary = shift == 0
            ? 'Rule: Each term equals the sum of the previous two'
            : 'Rule: Sum of previous two terms + $shift';
        distractors.addAll([
          full[4] + full[3] + (shift == 0 ? 1 : 0),
          full[4] * 2,
          full[5] + 4,
        ]);

      case SequenceFamily.squareOffset:
        final baseOffset = 1 + rng.nextInt(3);
        final c = (rng.nextInt(5) + 1) * (rng.nextInt(2) == 0 ? 1 : -1);
        full = [
          for (var i = 0; i < 6; i++)
            (i + baseOffset) * (i + baseOffset) + c,
        ];
        final cText = c >= 0 ? '+ $c' : '− ${c.abs()}';
        clue = 'Compare each number to consecutive perfect squares (1, 4, 9, 16...).';
        summary = 'Rule: Perfect squares ($baseOffset², ${baseOffset + 1}²...) $cText';
        final prevGap = full[4] - full[3];
        distractors.addAll([
          full[4] + prevGap + 1,
          (5 + baseOffset) * (5 + baseOffset),
          full[5] + 3,
        ]);
    }

    // Hard mode occasionally puts `?` in position 4 instead of always position 5.
    final missingIdx =
        (difficulty == Difficulty.hard && index >= 2 && rng.nextInt(2) == 0)
            ? 4
            : 5;
    final answer = full[missingIdx];
    final masked = <int?>[
      for (var i = 0; i < full.length; i++) i == missingIdx ? null : full[i],
    ];

    // If missingIdx == 4, ensure distractors sit near `answer`, not `full[5]`.
    final rawDistractors = missingIdx == 4
        ? <int>[answer + 2, answer - 2, answer + 5, answer - 4]
        : distractors;

    final picked = <int>{};
    for (final d in rawDistractors) {
      if (d != answer && d > 0) {
        picked.add(d);
        if (picked.length == 3) break;
      }
    }
    var step = 1;
    while (picked.length < 3) {
      final candidate = answer + (step.isOdd ? step : -step);
      if (candidate != answer && candidate > 0) {
        picked.add(candidate);
      }
      step++;
    }

    final options = [answer, ...picked];
    rng.shuffle(options);

    return SequencePuzzle(
      index: index,
      family: family,
      terms: masked,
      missingIndex: missingIdx,
      answer: answer,
      options: options,
      correctIndex: options.indexOf(answer),
      ruleClue: clue,
      ruleSummary: summary,
    );
  }

  static int calculateScore({
    required Difficulty difficulty,
    required int firstTryCorrect,
    required int totalPuzzles,
    required int hintsUsed,
    required int elapsedSeconds,
  }) {
    final perPuzzle = switch (difficulty) {
      Difficulty.easy => 80,
      Difficulty.medium => 100,
      Difficulty.hard => 125,
    };
    final base = firstTryCorrect * perPuzzle + (totalPuzzles - firstTryCorrect) * 25;
    final speedBonus = elapsedSeconds < 90 ? ((90 - elapsedSeconds) * 80 ~/ 90) : 0;
    final raw = base + speedBonus - (hintsUsed * 25);
    return max(50, raw);
  }

  static int calculateStars({
    required int firstTryCorrect,
    required int totalPuzzles,
    required int hintsUsed,
  }) {
    if (firstTryCorrect == totalPuzzles && hintsUsed == 0) return 3;
    if (firstTryCorrect >= totalPuzzles - 1) return 2;
    return 1;
  }
}
