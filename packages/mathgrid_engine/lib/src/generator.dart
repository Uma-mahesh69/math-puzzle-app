import 'evaluator.dart';
import 'independent_verifier.dart';
import 'models.dart';
import 'prng.dart';
import 'solver.dart';

class PuzzleGenerator {
  const PuzzleGenerator._();

  static const _compositeDigits = [2, 3, 4, 6, 8, 9];
  static const _allNonZeroDigits = [1, 2, 3, 4, 5, 6, 7, 8, 9];
  static const _allDigits = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];

  /// Generates a deterministic, mathematically verified puzzle with exactly one
  /// solution for [difficulty] and integer [seed].
  static MathGridPuzzle generate({
    required Difficulty difficulty,
    required int seed,
    String? id,
    bool verifyIndependently = true,
  }) {
    final puzzleId = id ?? 'practice:${difficulty.name}:$seed';
    final rng = SeededRng(seed);

    for (var attempt = 0; attempt < 200; attempt++) {
      final candidate = _tryGenerateOnce(
        id: puzzleId,
        difficulty: difficulty,
        seed: seed,
        rng: rng,
      );
      if (candidate == null) continue;

      if (!verifyIndependently ||
          IndependentPuzzleVerifier.hasUniqueSolution(candidate)) {
        return candidate;
      }
    }

    throw StateError(
      'Failed to generate unique ${difficulty.name} puzzle for seed $seed',
    );
  }

  /// Generates a puzzle from a string seed key (used for UTC daily puzzles).
  static MathGridPuzzle generateFromKey({
    required Difficulty difficulty,
    required String seedKey,
    required String id,
    bool verifyIndependently = true,
  }) {
    return generate(
      difficulty: difficulty,
      seed: fnv1a32(seedKey),
      id: id,
      verifyIndependently: verifyIndependently,
    );
  }

  static MathGridPuzzle? _tryGenerateOnce({
    required String id,
    required Difficulty difficulty,
    required int seed,
    required SeededRng rng,
  }) {
    final size = difficulty.size;
    final allowZero = difficulty == Difficulty.easy;

    // 1. Sample solution digits. For hard puzzles, bias toward composite digits
    // so exact integer divisions occur naturally across rows and columns.
    final solution = List.generate(size, (_) {
      return List.generate(size, (_) {
        if (allowZero) {
          return rng.pick(_allDigits);
        }
        if (difficulty == Difficulty.hard && rng.nextInt(10) < 6) {
          return rng.pick(_compositeDigits);
        }
        return rng.pick(_allNonZeroDigits);
      });
    });

    // 2. Sample valid row and column operators respecting exact division and
    // readable target bounds.
    final rowOps = <List<Operator>>[];
    final rowTargets = <int>[];
    for (var r = 0; r < size; r++) {
      final built = _buildLineOpsAndTarget(
        operands: solution[r],
        difficulty: difficulty,
        rng: rng,
      );
      if (built == null) return null;
      rowOps.add(built.$1);
      rowTargets.add(built.$2);
    }

    final colOps = <List<Operator>>[];
    final colTargets = <int>[];
    for (var c = 0; c < size; c++) {
      final colOperands = [for (var r = 0; r < size; r++) solution[r][c]];
      final built = _buildLineOpsAndTarget(
        operands: colOperands,
        difficulty: difficulty,
        rng: rng,
      );
      if (built == null) return null;
      colOps.add(built.$1);
      colTargets.add(built.$2);
    }

    // 3. Ensure difficulty-appropriate operator variety.
    if (!_hasExpectedOperatorMix(difficulty, rowOps, colOps)) {
      return null;
    }

    // 4. Carve blank cells while strictly preserving unique solvability.
    final clues = List.generate(
      size,
      (r) => List<int?>.from(solution[r]),
    );
    final coords = <(int, int)>[
      for (var r = 0; r < size; r++)
        for (var c = 0; c < size; c++) (r, c),
    ];
    rng.shuffle(coords);

    var blanks = 0;
    for (final (r, c) in coords) {
      if (blanks >= difficulty.targetBlanks) break;
      final saved = clues[r][c];
      clues[r][c] = null;

      final count = PuzzleSolver.countSolutions(
        size: size,
        clues: clues,
        rowOps: rowOps,
        colOps: colOps,
        rowTargets: rowTargets,
        colTargets: colTargets,
        limit: 2,
      );

      if (count == 1) {
        blanks++;
      } else {
        clues[r][c] = saved;
      }
    }

    if (blanks < difficulty.targetBlanks) {
      return null;
    }

    return MathGridPuzzle(
      id: id,
      difficulty: difficulty,
      clues: clues,
      solution: solution,
      rowOps: rowOps,
      colOps: colOps,
      rowTargets: rowTargets,
      colTargets: colTargets,
      seed: seed,
    );
  }

  static (List<Operator>, int)? _buildLineOpsAndTarget({
    required List<int> operands,
    required Difficulty difficulty,
    required SeededRng rng,
  }) {
    final opCount = operands.length - 1;
    final allowed = difficulty.allowedOperators;

    for (var tries = 0; tries < 12; tries++) {
      final ops = <Operator>[];
      var usedDiv = false;
      var term = operands[0];

      for (var i = 0; i < opCount; i++) {
        final nextVal = operands[i + 1];
        final candidates = <Operator>[];
        for (final op in allowed) {
          if (op == Operator.div) {
            if (!usedDiv &&
                nextVal >= 2 &&
                term != 0 &&
                term % nextVal == 0) {
              candidates.add(op);
            }
          } else if (op == Operator.mul) {
            // Avoid giant products on long chains.
            if ((term * nextVal).abs() <= 81) {
              candidates.add(op);
            }
          } else {
            candidates.add(op);
          }
        }
        if (candidates.isEmpty) {
          candidates.add(Operator.add);
        }

        // Slightly favor div/mul when available so medium/hard stay rich.
        Operator chosen;
        if (candidates.contains(Operator.div) && rng.nextInt(10) < 5) {
          chosen = Operator.div;
        } else {
          chosen = rng.pick(candidates);
        }
        ops.add(chosen);

        switch (chosen) {
          case Operator.mul:
            term *= nextVal;
          case Operator.div:
            term ~/= nextVal;
            usedDiv = true;
          case Operator.add:
          case Operator.sub:
            term = nextVal;
        }
      }

      final result = evaluateEquation(operands, ops);
      if (result != null &&
          result >= difficulty.minResult &&
          result <= difficulty.maxResult) {
        return (ops, result);
      }
    }
    return null;
  }

  static bool _hasExpectedOperatorMix(
    Difficulty difficulty,
    List<List<Operator>> rowOps,
    List<List<Operator>> colOps,
  ) {
    var addCount = 0;
    var subCount = 0;
    var mulCount = 0;
    var divCount = 0;

    for (final list in [...rowOps, ...colOps]) {
      for (final op in list) {
        switch (op) {
          case Operator.add:
            addCount++;
          case Operator.sub:
            subCount++;
          case Operator.mul:
            mulCount++;
          case Operator.div:
            divCount++;
        }
      }
    }

    switch (difficulty) {
      case Difficulty.easy:
        return addCount >= 1 && subCount >= 1;
      case Difficulty.medium:
        return mulCount >= 2 && (addCount + subCount) >= 2;
      case Difficulty.hard:
        return divCount >= 1 && mulCount >= 2;
    }
  }
}
