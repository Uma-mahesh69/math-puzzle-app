import 'models.dart';

/// Evaluates an arithmetic equation using standard order of operations:
/// `×` and `÷` left-to-right before `+` and `−`.
///
/// Returns `null` if any division divides by zero or leaves a non-zero
/// remainder.
int? evaluateEquation(List<int> operands, List<Operator> ops) {
  if (operands.length != ops.length + 1) {
    throw ArgumentError('Expected operands.length == ops.length + 1');
  }
  if (operands.isEmpty) return null;

  var total = 0;
  var term = operands[0];
  var sign = 1;

  for (var i = 0; i < ops.length; i++) {
    final op = ops[i];
    final val = operands[i + 1];
    switch (op) {
      case Operator.mul:
        term *= val;
      case Operator.div:
        if (val == 0 || term % val != 0) {
          return null;
        }
        term ~/= val;
      case Operator.add:
        total += sign * term;
        term = val;
        sign = 1;
      case Operator.sub:
        total += sign * term;
        term = val;
        sign = -1;
    }
  }
  return total + sign * term;
}
