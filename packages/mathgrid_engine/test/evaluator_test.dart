import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:test/test.dart';

void main() {
  group('evaluateEquation (PEMDAS)', () {
    test('evaluates addition and subtraction left-to-right', () {
      expect(
        evaluateEquation([9, 3, 2], [Operator.sub, Operator.add]),
        equals(8),
      );
      expect(
        evaluateEquation([4, 7, 5, 2], [Operator.add, Operator.sub, Operator.sub]),
        equals(4),
      );
    });

    test('applies multiplication and division before addition and subtraction', () {
      expect(
        evaluateEquation([2, 3, 4], [Operator.add, Operator.mul]),
        equals(14),
      );
      expect(
        evaluateEquation([10, 8, 2, 3], [Operator.sub, Operator.div, Operator.add]),
        equals(9),
      );
      expect(
        evaluateEquation([8, 4, 3], [Operator.div, Operator.mul]),
        equals(6),
      );
    });

    test('rejects division by zero and non-integer division', () {
      expect(evaluateEquation([6, 0], [Operator.div]), isNull);
      expect(evaluateEquation([7, 2], [Operator.div]), isNull);
      expect(evaluateEquation([5, 6, 4], [Operator.add, Operator.div]), isNull);
    });
  });

  group('SeededRng', () {
    test('produces identical sequences for identical seeds and keys', () {
      final a = SeededRng.fromString('v1:daily:2026-11-27');
      final b = SeededRng.fromString('v1:daily:2026-11-27');
      final seqA = [for (var i = 0; i < 25; i++) a.nextInt(1000)];
      final seqB = [for (var i = 0; i < 25; i++) b.nextInt(1000)];
      expect(seqA, equals(seqB));
    });

    test('produces different sequences for consecutive dates', () {
      final a = SeededRng.fromString('v1:daily:2026-11-27');
      final b = SeededRng.fromString('v1:daily:2026-11-28');
      final seqA = [for (var i = 0; i < 10; i++) a.nextInt(1000)];
      final seqB = [for (var i = 0; i < 10; i++) b.nextInt(1000)];
      expect(seqA, isNot(equals(seqB)));
    });
  });
}
