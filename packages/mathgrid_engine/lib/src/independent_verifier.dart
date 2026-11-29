import 'models.dart';

/// Completely independent exact solver used to mathematically prove uniqueness
/// without sharing any propagation or expression evaluation code with
/// [PuzzleSolver] or [evaluateEquation].
class IndependentPuzzleVerifier {
  const IndependentPuzzleVerifier._();

  /// Returns `true` iff [puzzle] has at least one valid solution, its stored
  /// `solution` is valid, and no second distinct solution exists.
  static bool hasUniqueSolution(MathGridPuzzle puzzle) {
    final size = puzzle.size;
    final grid = List.generate(
      size,
      (r) => List<int?>.generate(size, (c) => puzzle.clues[r][c]),
    );

    // 1. Independently validate stored solution against every equation.
    for (var r = 0; r < size; r++) {
      final val = _shuntingYardEval(puzzle.solution[r], puzzle.rowOps[r]);
      if (val != puzzle.rowTargets[r]) return false;
    }
    for (var c = 0; c < size; c++) {
      final colVals = [for (var r = 0; r < size; r++) puzzle.solution[r][c]];
      final val = _shuntingYardEval(colVals, puzzle.colOps[c]);
      if (val != puzzle.colTargets[c]) return false;
    }

    // 2. Order blank cells by greedy equation completion so completed lines
    // prune branches immediately without domain bitmasks.
    final blanks = _orderBlanksByEquationCompletion(puzzle);
    final allowedDigits = List.generate(size, (r) {
      return List.generate(size, (c) {
        if (puzzle.clues[r][c] != null) return <int>[];
        if (_touchesMulOrDiv(puzzle, r, c)) {
          return const [1, 2, 3, 4, 5, 6, 7, 8, 9];
        }
        return const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
      });
    });

    final count = _backtrackCount(
      puzzle: puzzle,
      grid: grid,
      blanks: blanks,
      depth: 0,
      allowedDigits: allowedDigits,
      limit: 2,
    );
    return count == 1;
  }

  static bool _touchesMulOrDiv(MathGridPuzzle puzzle, int r, int c) {
    if (c > 0 && puzzle.rowOps[r][c - 1].isMultiplicative) return true;
    if (c < puzzle.size - 1 && puzzle.rowOps[r][c].isMultiplicative) return true;
    if (r > 0 && puzzle.colOps[c][r - 1].isMultiplicative) return true;
    if (r < puzzle.size - 1 && puzzle.colOps[c][r].isMultiplicative) return true;
    return false;
  }

  static List<(int, int)> _orderBlanksByEquationCompletion(
    MathGridPuzzle puzzle,
  ) {
    final size = puzzle.size;
    final remaining = <(int, int)>{};
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (puzzle.clues[r][c] == null) {
          remaining.add((r, c));
        }
      }
    }

    final ordered = <(int, int)>[];
    while (remaining.isNotEmpty) {
      // Count remaining blanks in each row and column.
      final rowRem = List<int>.filled(size, 0);
      final colRem = List<int>.filled(size, 0);
      for (final (r, c) in remaining) {
        rowRem[r]++;
        colRem[c]++;
      }

      // Pick the cell that minimizes min(rowRem[r], colRem[c]), breaking ties
      // by rowRem[r] + colRem[c].
      (int, int)? best;
      var bestPrimary = 999;
      var bestSecondary = 999;
      for (final cell in remaining) {
        final (r, c) = cell;
        final primary = rowRem[r] < colRem[c] ? rowRem[r] : colRem[c];
        final secondary = rowRem[r] + colRem[c];
        if (primary < bestPrimary ||
            (primary == bestPrimary && secondary < bestSecondary)) {
          bestPrimary = primary;
          bestSecondary = secondary;
          best = cell;
        }
      }
      ordered.add(best!);
      remaining.remove(best);
    }
    return ordered;
  }

  static int _backtrackCount({
    required MathGridPuzzle puzzle,
    required List<List<int?>> grid,
    required List<(int, int)> blanks,
    required int depth,
    required List<List<List<int>>> allowedDigits,
    required int limit,
  }) {
    if (depth == blanks.length) {
      return 1;
    }

    final (r, c) = blanks[depth];
    final size = puzzle.size;
    var found = 0;

    for (final d in allowedDigits[r][c]) {
      grid[r][c] = d;

      // Check row r if it is now completely filled.
      var rowFull = true;
      for (var j = 0; j < size; j++) {
        if (grid[r][j] == null) {
          rowFull = false;
          break;
        }
      }
      if (rowFull) {
        final vals = [for (var j = 0; j < size; j++) grid[r][j]!];
        if (_shuntingYardEval(vals, puzzle.rowOps[r]) != puzzle.rowTargets[r]) {
          continue;
        }
      }

      // Check column c if it is now completely filled.
      var colFull = true;
      for (var i = 0; i < size; i++) {
        if (grid[i][c] == null) {
          colFull = false;
          break;
        }
      }
      if (colFull) {
        final vals = [for (var i = 0; i < size; i++) grid[i][c]!];
        if (_shuntingYardEval(vals, puzzle.colOps[c]) != puzzle.colTargets[c]) {
          continue;
        }
      }

      found += _backtrackCount(
        puzzle: puzzle,
        grid: grid,
        blanks: blanks,
        depth: depth + 1,
        allowedDigits: allowedDigits,
        limit: limit - found,
      );
      if (found >= limit) {
        grid[r][c] = null;
        return found;
      }
    }

    grid[r][c] = null;
    return found;
  }

  /// Independent Shunting-Yard evaluator (explicit operator & value stacks).
  static int? _shuntingYardEval(List<int> operands, List<Operator> ops) {
    final values = <int>[operands[0]];
    final opStack = <Operator>[];

    int precedence(Operator op) => op.isMultiplicative ? 2 : 1;

    bool applyTop() {
      final op = opStack.removeLast();
      final rhs = values.removeLast();
      final lhs = values.removeLast();
      switch (op) {
        case Operator.add:
          values.add(lhs + rhs);
        case Operator.sub:
          values.add(lhs - rhs);
        case Operator.mul:
          values.add(lhs * rhs);
        case Operator.div:
          if (rhs == 0 || lhs % rhs != 0) return false;
          values.add(lhs ~/ rhs);
      }
      return true;
    }

    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      while (opStack.isNotEmpty && precedence(opStack.last) >= precedence(op)) {
        if (!applyTop()) return null;
      }
      opStack.add(op);
      values.add(operands[i + 1]);
    }
    while (opStack.isNotEmpty) {
      if (!applyTop()) return null;
    }
    return values.single;
  }
}
