import 'dart:math';

import 'models.dart';
import 'prng.dart';

enum OpsPromptKind {
  evaluate,
  missingOperand,
  missingOperator,
  compare,
}

class OpsSprintPrompt {
  const OpsSprintPrompt({
    required this.index,
    required this.kind,
    required this.promptText,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final int index;
  final OpsPromptKind kind;
  final String promptText;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctAnswer => options[correctIndex];
}

class OpsSprintEngine {
  const OpsSprintEngine._();

  /// Generates a deterministic deck of [count] rapid mental-math challenges
  /// for [difficulty] and [seed]. Difficulty ramps gently across the deck.
  static List<OpsSprintPrompt> generateDeck({
    required Difficulty difficulty,
    required int seed,
    int count = 60,
  }) {
    final rng = SeededRng(seed);
    final deck = <OpsSprintPrompt>[];

    for (var i = 0; i < count; i++) {
      final tierBoost = (i ~/ 8).clamp(0, 3);
      final kind = _pickKind(rng, i);
      deck.add(
        _buildPrompt(
          index: i,
          kind: kind,
          difficulty: difficulty,
          tierBoost: tierBoost,
          rng: rng,
        ),
      );
    }
    return deck;
  }

  static OpsPromptKind _pickKind(SeededRng rng, int index) {
    // Keep opening prompts immediately intuitive, then mix all 4 kinds.
    if (index < 2) return OpsPromptKind.evaluate;
    return OpsPromptKind.values[rng.nextInt(OpsPromptKind.values.length)];
  }

  static OpsSprintPrompt _buildPrompt({
    required int index,
    required OpsPromptKind kind,
    required Difficulty difficulty,
    required int tierBoost,
    required SeededRng rng,
  }) {
    switch (kind) {
      case OpsPromptKind.evaluate:
        return _buildEvaluate(index, difficulty, tierBoost, rng);
      case OpsPromptKind.missingOperand:
        return _buildMissingOperand(index, difficulty, tierBoost, rng);
      case OpsPromptKind.missingOperator:
        return _buildMissingOperator(index, difficulty, tierBoost, rng);
      case OpsPromptKind.compare:
        return _buildCompare(index, difficulty, tierBoost, rng);
    }
  }

  static (int a, int b, Operator op, int ans) _sampleBinary(
    Difficulty difficulty,
    int tierBoost,
    SeededRng rng,
  ) {
    final allowMulDiv = difficulty != Difficulty.easy || tierBoost >= 2;
    final opPool = <Operator>[
      Operator.add,
      Operator.sub,
      if (allowMulDiv) Operator.mul,
      if (difficulty == Difficulty.hard ||
          (difficulty == Difficulty.medium && tierBoost >= 1))
        Operator.div,
    ];
    final op = rng.pick(opPool);

    switch (op) {
      case Operator.add:
        final maxVal = switch (difficulty) {
          Difficulty.easy => 18 + tierBoost * 8,
          Difficulty.medium => 45 + tierBoost * 15,
          Difficulty.hard => 85 + tierBoost * 25,
        };
        final a = 4 + rng.nextInt(maxVal);
        final b = 3 + rng.nextInt(maxVal);
        return (a, b, op, a + b);
      case Operator.sub:
        final maxVal = switch (difficulty) {
          Difficulty.easy => 20 + tierBoost * 8,
          Difficulty.medium => 55 + tierBoost * 15,
          Difficulty.hard => 95 + tierBoost * 25,
        };
        final b = 3 + rng.nextInt(maxVal ~/ 2 + 4);
        final ans = 2 + rng.nextInt(maxVal ~/ 2 + 6);
        final a = b + ans;
        return (a, b, op, ans);
      case Operator.mul:
        final maxA = switch (difficulty) {
          Difficulty.easy => 9,
          Difficulty.medium => 12 + tierBoost * 2,
          Difficulty.hard => 18 + tierBoost * 3,
        };
        final maxB = switch (difficulty) {
          Difficulty.easy => 9,
          Difficulty.medium => 12,
          Difficulty.hard => 14 + tierBoost,
        };
        final a = 2 + rng.nextInt(maxA - 1);
        final b = 2 + rng.nextInt(maxB - 1);
        return (a, b, op, a * b);
      case Operator.div:
        final maxDiv = difficulty == Difficulty.hard ? 14 + tierBoost : 11;
        final maxQ = difficulty == Difficulty.hard ? 16 + tierBoost * 2 : 12;
        final b = 2 + rng.nextInt(maxDiv - 1);
        final ans = 2 + rng.nextInt(maxQ - 1);
        final a = b * ans;
        return (a, b, op, ans);
    }
  }

  static OpsSprintPrompt _buildEvaluate(
    int index,
    Difficulty difficulty,
    int tierBoost,
    SeededRng rng,
  ) {
    // Hard tier occasionally introduces two-step PEMDAS expressions.
    if (difficulty == Difficulty.hard && tierBoost >= 1 && rng.nextInt(3) == 0) {
      final a = 3 + rng.nextInt(9);
      final b = 2 + rng.nextInt(9);
      final c = 2 + rng.nextInt(15);
      final addTail = rng.nextInt(2) == 0;
      final ans = addTail ? (a * b + c) : (a * b - c);
      final tailSign = addTail ? '+' : '−';
      final expr = '$a × $b $tailSign $c = ?';
      final wrongOrder = addTail ? a * (b + c) : a * (b - c);
      final distractors = _intDistractors(
        ans: ans,
        rng: rng,
        candidates: [wrongOrder, ans + 2, ans - 2, ans + 10, ans - 10, ans + 1],
      );
      return _assembleIntPrompt(
        index: index,
        kind: OpsPromptKind.evaluate,
        promptText: expr,
        answer: ans,
        distractors: distractors,
        explanation: '$a × $b = ${a * b}, $tailSign $c = $ans',
        rng: rng,
      );
    }

    final (a, b, op, ans) = _sampleBinary(difficulty, tierBoost, rng);
    final distractors = _intDistractors(
      ans: ans,
      rng: rng,
      candidates: [
        ans + 1,
        ans - 1,
        ans + 2,
        ans - 2,
        ans + 10,
        ans - 10,
        if (op == Operator.mul) a * (b + 1),
        if (op == Operator.mul) (a - 1) * b,
      ],
    );
    return _assembleIntPrompt(
      index: index,
      kind: OpsPromptKind.evaluate,
      promptText: '$a ${op.symbol} $b = ?',
      answer: ans,
      distractors: distractors,
      explanation: '$a ${op.symbol} $b = $ans',
      rng: rng,
    );
  }

  static OpsSprintPrompt _buildMissingOperand(
    int index,
    Difficulty difficulty,
    int tierBoost,
    SeededRng rng,
  ) {
    final (a, b, op, ans) = _sampleBinary(difficulty, tierBoost, rng);
    final hideFirst = rng.nextInt(2) == 0;
    final missing = hideFirst ? a : b;
    final promptText = hideFirst
        ? '? ${op.symbol} $b = $ans'
        : '$a ${op.symbol} ? = $ans';

    final distractors = _intDistractors(
      ans: missing,
      rng: rng,
      candidates: [
        missing + 1,
        missing - 1,
        missing + 2,
        missing - 2,
        missing + 4,
        missing + 10,
      ],
    );
    return _assembleIntPrompt(
      index: index,
      kind: OpsPromptKind.missingOperand,
      promptText: promptText,
      answer: missing,
      distractors: distractors,
      explanation: '$a ${op.symbol} $b = $ans (missing: $missing)',
      rng: rng,
    );
  }

  static OpsSprintPrompt _buildMissingOperator(
    int index,
    Difficulty difficulty,
    int tierBoost,
    SeededRng rng,
  ) {
    // Pick a binary expression whose result differs under all 4 basic ops.
    for (var tries = 0; tries < 20; tries++) {
      final (a, b, op, ans) = _sampleBinary(difficulty, tierBoost, rng);
      final results = <int>{a + b, a - b, a * b};
      if (b != 0 && a % b == 0) results.add(a ~/ b);
      // Require distinct values so operator is unambiguous!
      final expectedDistinct = (b != 0 && a % b == 0) ? 4 : 3;
      if (results.length >= expectedDistinct &&
          !((op == Operator.add && a * b == a + b) ||
              (op == Operator.mul && a + b == a * b) ||
              (op == Operator.sub && b != 0 && a % b == 0 && a - b == a ~/ b))) {
        final ops = [Operator.add, Operator.sub, Operator.mul, Operator.div];
        final correctIdx = ops.indexOf(op);
        return OpsSprintPrompt(
          index: index,
          kind: OpsPromptKind.missingOperator,
          promptText: '$a [ ? ] $b = $ans',
          options: [for (final o in ops) o.symbol],
          correctIndex: correctIdx,
          explanation: '$a ${op.symbol} $b = $ans',
        );
      }
    }
    return _buildEvaluate(index, difficulty, tierBoost, rng);
  }

  static OpsSprintPrompt _buildCompare(
    int index,
    Difficulty difficulty,
    int tierBoost,
    SeededRng rng,
  ) {
    final (a1, b1, op1, v1) = _sampleBinary(difficulty, tierBoost, rng);
    var (a2, b2, op2, v2) = _sampleBinary(difficulty, tierBoost, rng);

    // Keep comparisons tight so they actually test mental estimation!
    if ((v1 - v2).abs() > 20) {
      final delta = rng.nextInt(9) - 4;
      final target = max(2, v1 + delta);
      if (target >= 6 && rng.nextInt(2) == 0) {
        a2 = target ~/ 2;
        b2 = target - a2;
        op2 = Operator.add;
        v2 = a2 + b2;
      } else {
        a2 = target + 5;
        b2 = 5;
        op2 = Operator.sub;
        v2 = a2 - b2;
      }
    }

    final symbol = v1 > v2 ? '>' : (v1 < v2 ? '<' : '=');
    const options = ['<', '=', '>'];
    return OpsSprintPrompt(
      index: index,
      kind: OpsPromptKind.compare,
      promptText: '$a1 ${op1.symbol} $b1   [ ? ]   $a2 ${op2.symbol} $b2',
      options: options,
      correctIndex: options.indexOf(symbol),
      explanation: '$v1 $symbol $v2',
    );
  }

  static List<int> _intDistractors({
    required int ans,
    required SeededRng rng,
    required List<int> candidates,
  }) {
    final picked = <int>{};
    for (final c in candidates) {
      if (c != ans && c >= 0) {
        picked.add(c);
        if (picked.length == 3) break;
      }
    }
    var offset = 1;
    while (picked.length < 3) {
      final cand = ans + (rng.nextInt(2) == 0 ? offset : -offset);
      if (cand != ans && cand >= 0) {
        picked.add(cand);
      }
      offset++;
    }
    return picked.toList();
  }

  static OpsSprintPrompt _assembleIntPrompt({
    required int index,
    required OpsPromptKind kind,
    required String promptText,
    required int answer,
    required List<int> distractors,
    required String explanation,
    required SeededRng rng,
  }) {
    final values = [answer, ...distractors];
    rng.shuffle(values);
    return OpsSprintPrompt(
      index: index,
      kind: kind,
      promptText: promptText,
      options: [for (final v in values) '$v'],
      correctIndex: values.indexOf(answer),
      explanation: explanation,
    );
  }

  static int calculateScore({
    required int correctCount,
    required int wrongCount,
    required int bestCombo,
    required int totalAnswered,
  }) {
    if (correctCount <= 0) return 0;
    final accuracy = totalAnswered > 0 ? correctCount / totalAnswered : 0.0;
    final base = correctCount * 20;
    final comboBonus = bestCombo * 8;
    final precisionBonus = (accuracy >= 0.90 && correctCount >= 8) ? 40 : 0;
    final penalty = wrongCount * 5;
    return max(20, base + comboBonus + precisionBonus - penalty);
  }

  static int calculateStars({
    required int correctCount,
    required int totalAnswered,
    required Difficulty difficulty,
  }) {
    if (correctCount == 0) return 1;
    final acc = totalAnswered > 0 ? correctCount / totalAnswered : 0.0;
    final threeStarTarget = switch (difficulty) {
      Difficulty.easy => 14,
      Difficulty.medium => 12,
      Difficulty.hard => 10,
    };
    if (correctCount >= threeStarTarget && acc >= 0.85) return 3;
    if (correctCount >= 7 && acc >= 0.70) return 2;
    return 1;
  }
}
