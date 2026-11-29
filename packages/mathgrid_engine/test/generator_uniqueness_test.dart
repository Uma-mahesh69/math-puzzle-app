import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:test/test.dart';

void main() {
  const seedsPerDifficulty = 5000;

  for (final difficulty in Difficulty.values) {
    test(
      'generates $seedsPerDifficulty unique ${difficulty.label} puzzles with independent verification',
      () {
        final timingsUs = <int>[];
        final sw = Stopwatch();

        for (var i = 0; i < seedsPerDifficulty; i++) {
          final seed = 100000 + i * 7919;
          sw
            ..reset()
            ..start();
          final puzzle = PuzzleGenerator.generate(
            difficulty: difficulty,
            seed: seed,
            verifyIndependently: false,
          );
          sw.stop();
          timingsUs.add(sw.elapsedMicroseconds);

          expect(puzzle.blankCount, equals(difficulty.targetBlanks));
          expect(
            IndependentPuzzleVerifier.hasUniqueSolution(puzzle),
            isTrue,
            reason:
                'Seed $seed (${difficulty.name}) failed independent uniqueness check',
          );
        }

        timingsUs.sort();
        final meanMs =
            timingsUs.reduce((a, b) => a + b) / timingsUs.length / 1000.0;
        final p95Ms =
            timingsUs[(timingsUs.length * 0.95).floor()] / 1000.0;
        final maxMs = timingsUs.last / 1000.0;

        // Print benchmark metrics cleanly into test output for verification report.
        // ignore: avoid_print
        print(
          '[BENCH ${difficulty.label}] n=$seedsPerDifficulty '
          'mean=${meanMs.toStringAsFixed(2)}ms '
          'p95=${p95Ms.toStringAsFixed(2)}ms '
          'max=${maxMs.toStringAsFixed(2)}ms',
        );

        expect(p95Ms, lessThan(100.0));
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );
  }
}
