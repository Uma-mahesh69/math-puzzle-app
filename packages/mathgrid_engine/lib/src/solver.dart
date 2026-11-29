import 'evaluator.dart';
import 'models.dart';

const int allDigitsMask = 0x3FF; // bits 0..9
const int nonZeroDigitsMask = 0x3FE; // bits 1..9

/// Fast domain-propagating MRV backtracking solver used during puzzle
/// generation to count solutions up to [limit].
class PuzzleSolver {
  const PuzzleSolver._();

  static int countSolutions({
    required int size,
    required List<List<int?>> clues,
    required List<List<Operator>> rowOps,
    required List<List<Operator>> colOps,
    required List<int> rowTargets,
    required List<int> colTargets,
    int limit = 2,
  }) {
    final totalCells = size * size;
    final domains = List<int>.filled(totalCells, allDigitsMask);

    // Precompute cell restriction masks: cells adjacent to * or / cannot be 0
    // if used as divisors, and disallowing 0 next to * or / keeps equations
    // non-degenerate.
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        final clue = clues[r][c];
        if (clue != null) {
          domains[r * size + c] = 1 << clue;
        } else if (_touchesMultiplicative(size, r, c, rowOps, colOps)) {
          domains[r * size + c] = nonZeroDigitsMask;
        }
      }
    }

    final rowBuf = List<int>.filled(size, 0);
    final colBuf = List<int>.filled(size, 0);

    return _search(
      size: size,
      domains: domains,
      rowOps: rowOps,
      colOps: colOps,
      rowTargets: rowTargets,
      colTargets: colTargets,
      rowBuf: rowBuf,
      colBuf: colBuf,
      limit: limit,
    );
  }

  static bool _touchesMultiplicative(
    int size,
    int r,
    int c,
    List<List<Operator>> rowOps,
    List<List<Operator>> colOps,
  ) {
    if (c > 0 && rowOps[r][c - 1].isMultiplicative) return true;
    if (c < size - 1 && rowOps[r][c].isMultiplicative) return true;
    if (r > 0 && colOps[c][r - 1].isMultiplicative) return true;
    if (r < size - 1 && colOps[c][r].isMultiplicative) return true;
    return false;
  }

  static int _search({
    required int size,
    required List<int> domains,
    required List<List<Operator>> rowOps,
    required List<List<Operator>> colOps,
    required List<int> rowTargets,
    required List<int> colTargets,
    required List<int> rowBuf,
    required List<int> colBuf,
    required int limit,
  }) {
    if (!_propagate(
      size: size,
      domains: domains,
      rowOps: rowOps,
      colOps: colOps,
      rowTargets: rowTargets,
      colTargets: colTargets,
      rowBuf: rowBuf,
      colBuf: colBuf,
    )) {
      return 0;
    }

    // Pick unassigned cell with Minimum Remaining Values (smallest domain).
    var bestIdx = -1;
    var bestCount = 100;
    for (var i = 0; i < domains.length; i++) {
      final mask = domains[i];
      if (mask == 0) return 0;
      final count = _popCount(mask);
      if (count > 1 && count < bestCount) {
        bestCount = count;
        bestIdx = i;
        if (bestCount == 2) break;
      }
    }

    // Every cell has exactly 1 value and propagation confirmed all equations.
    if (bestIdx == -1) {
      return 1;
    }

    var solutions = 0;
    final mask = domains[bestIdx];
    for (var digit = 0; digit <= 9; digit++) {
      if ((mask & (1 << digit)) == 0) continue;
      final nextDomains = List<int>.from(domains);
      nextDomains[bestIdx] = 1 << digit;
      solutions += _search(
        size: size,
        domains: nextDomains,
        rowOps: rowOps,
        colOps: colOps,
        rowTargets: rowTargets,
        colTargets: colTargets,
        rowBuf: rowBuf,
        colBuf: colBuf,
        limit: limit - solutions,
      );
      if (solutions >= limit) {
        return solutions;
      }
    }
    return solutions;
  }

  static bool _propagate({
    required int size,
    required List<int> domains,
    required List<List<Operator>> rowOps,
    required List<List<Operator>> colOps,
    required List<int> rowTargets,
    required List<int> colTargets,
    required List<int> rowBuf,
    required List<int> colBuf,
  }) {
    var changed = true;
    while (changed) {
      changed = false;
      for (var r = 0; r < size; r++) {
        final res = _propagateLine(
          size: size,
          domains: domains,
          indices: [for (var c = 0; c < size; c++) r * size + c],
          ops: rowOps[r],
          target: rowTargets[r],
          buf: rowBuf,
        );
        if (res == -1) return false;
        if (res == 1) changed = true;
      }
      for (var c = 0; c < size; c++) {
        final res = _propagateLine(
          size: size,
          domains: domains,
          indices: [for (var r = 0; r < size; r++) r * size + c],
          ops: colOps[c],
          target: colTargets[c],
          buf: colBuf,
        );
        if (res == -1) return false;
        if (res == 1) changed = true;
      }
    }
    return true;
  }

  /// Returns `-1` on contradiction, `1` if any domain narrowed, `0` otherwise.
  static int _propagateLine({
    required int size,
    required List<int> domains,
    required List<int> indices,
    required List<Operator> ops,
    required int target,
    required List<int> buf,
  }) {
    final openPositions = <int>[];
    for (var i = 0; i < size; i++) {
      final m = domains[indices[i]];
      if (m == 0) return -1;
      if (_popCount(m) == 1) {
        buf[i] = _singleDigit(m);
      } else {
        openPositions.add(i);
      }
    }

    if (openPositions.isEmpty) {
      return evaluateEquation(buf, ops) == target ? 0 : -1;
    }
    if (openPositions.length > 2) {
      return 0;
    }

    var changed = 0;
    if (openPositions.length == 1) {
      final p = openPositions[0];
      final oldMask = domains[indices[p]];
      var newMask = 0;
      for (var d = 0; d <= 9; d++) {
        if ((oldMask & (1 << d)) == 0) continue;
        buf[p] = d;
        if (evaluateEquation(buf, ops) == target) {
          newMask |= (1 << d);
        }
      }
      if (newMask == 0) return -1;
      if (newMask != oldMask) {
        domains[indices[p]] = newMask;
        changed = 1;
      }
      return changed;
    }

    // Exactly 2 open cells in this equation (at most 100 pairs).
    final p0 = openPositions[0];
    final p1 = openPositions[1];
    final old0 = domains[indices[p0]];
    final old1 = domains[indices[p1]];
    var new0 = 0;
    var new1 = 0;

    for (var d0 = 0; d0 <= 9; d0++) {
      if ((old0 & (1 << d0)) == 0) continue;
      buf[p0] = d0;
      for (var d1 = 0; d1 <= 9; d1++) {
        if ((old1 & (1 << d1)) == 0) continue;
        buf[p1] = d1;
        if (evaluateEquation(buf, ops) == target) {
          new0 |= (1 << d0);
          new1 |= (1 << d1);
        }
      }
    }
    if (new0 == 0 || new1 == 0) return -1;
    if (new0 != old0) {
      domains[indices[p0]] = new0;
      changed = 1;
    }
    if (new1 != old1) {
      domains[indices[p1]] = new1;
      changed = 1;
    }
    return changed;
  }

  static int _popCount(int mask) {
    var m = mask;
    var count = 0;
    while (m != 0) {
      m &= (m - 1);
      count++;
    }
    return count;
  }

  static int _singleDigit(int singleBitMask) {
    var d = 0;
    var m = singleBitMask;
    while ((m & 1) == 0) {
      m >>= 1;
      d++;
    }
    return d;
  }
}
