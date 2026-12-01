enum GameId {
  mathGrid('mathgrid', 'GRD', 'MathGrid', SkillPillar.logic),
  opsSprint('ops_sprint', 'SPR', 'Ops Sprint', SkillPillar.speed),
  sequenceLab('sequence_lab', 'SEQ', 'Sequence Lab', SkillPillar.patterns),
  echoGrid('echo_grid', 'ECH', 'Echo Grid', SkillPillar.memory);

  const GameId(this.storageKey, this.shortCode, this.title, this.pillar);

  final String storageKey;
  final String shortCode;
  final String title;
  final SkillPillar pillar;

  static GameId? fromStorageKey(String raw) {
    for (final g in values) {
      if (g.storageKey == raw) return g;
    }
    return null;
  }

  static GameId? fromShortCode(String raw) {
    final upper = raw.toUpperCase();
    for (final g in values) {
      if (g.shortCode == upper) return g;
    }
    return null;
  }
}

enum SkillPillar {
  logic('logic', 'Logic'),
  speed('speed', 'Speed'),
  patterns('patterns', 'Patterns'),
  memory('memory', 'Memory');

  const SkillPillar(this.key, this.label);

  final String key;
  final String label;
}

enum Operator {
  add('+', '+'),
  sub('−', '-'),
  mul('×', '*'),
  div('÷', '/');

  const Operator(this.symbol, this.ascii);

  final String symbol;
  final String ascii;

  bool get isMultiplicative => this == Operator.mul || this == Operator.div;
}

enum Difficulty {
  easy(
    label: 'Easy',
    size: 3,
    targetBlanks: 5,
    minResult: 0,
    maxResult: 45,
    baseScore: 100,
    parSeconds: 120,
    allowedOperators: [Operator.add, Operator.sub],
  ),
  medium(
    label: 'Medium',
    size: 4,
    targetBlanks: 8,
    minResult: -20,
    maxResult: 99,
    baseScore: 250,
    parSeconds: 240,
    allowedOperators: [Operator.add, Operator.sub, Operator.mul],
  ),
  hard(
    label: 'Hard',
    size: 5,
    targetBlanks: 11,
    minResult: -30,
    maxResult: 120,
    baseScore: 500,
    parSeconds: 420,
    allowedOperators: [Operator.add, Operator.sub, Operator.mul, Operator.div],
  );

  const Difficulty({
    required this.label,
    required this.size,
    required this.targetBlanks,
    required this.minResult,
    required this.maxResult,
    required this.baseScore,
    required this.parSeconds,
    required this.allowedOperators,
  });

  final String label;
  final int size;
  final int targetBlanks;
  final int minResult;
  final int maxResult;
  final int baseScore;
  final int parSeconds;
  final List<Operator> allowedOperators;
}

class MathGridPuzzle {
  MathGridPuzzle({
    required this.id,
    required this.difficulty,
    required this.clues,
    required this.solution,
    required this.rowOps,
    required this.colOps,
    required this.rowTargets,
    required this.colTargets,
    required this.seed,
  }) : size = difficulty.size;

  final String id;
  final Difficulty difficulty;
  final int size;

  /// `size x size` grid of clue digits (`null` means player must fill).
  final List<List<int?>> clues;

  /// `size x size` unique solution digits (`0..9`).
  final List<List<int>> solution;

  /// `size` rows, each with `size - 1` horizontal operators.
  final List<List<Operator>> rowOps;

  /// `size` columns, each with `size - 1` vertical operators.
  final List<List<Operator>> colOps;

  /// Target integer result for each row.
  final List<int> rowTargets;

  /// Target integer result for each column.
  final List<int> colTargets;

  final int seed;

  int get blankCount {
    var count = 0;
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (clues[r][c] == null) count++;
      }
    }
    return count;
  }

  bool isGiven(int r, int c) => clues[r][c] != null;

  List<List<int?>> createEmptyPlayerGrid() => List.generate(
        size,
        (r) => List<int?>.from(clues[r]),
      );

  /// Returns `(row, col)` coordinates of blank cells whose current entry does
  /// not match the unique solution.
  List<(int, int)> findIncorrectCells(List<List<int?>> playerGrid) {
    final errors = <(int, int)>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (clues[r][c] != null) continue;
        final val = playerGrid[r][c];
        if (val != null && val != solution[r][c]) {
          errors.add((r, c));
        }
      }
    }
    return errors;
  }

  bool isCompleteAndValid(List<List<int?>> playerGrid) {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (playerGrid[r][c] != solution[r][c]) {
          return false;
        }
      }
    }
    return true;
  }
}
