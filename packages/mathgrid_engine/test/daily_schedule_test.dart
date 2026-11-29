import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:test/test.dart';

void main() {
  group('DailySchedule UTC boundary and determinism', () {
    test('same UTC date always generates identical puzzle', () {
      final dt1 = DateTime.utc(2026, 12, 1, 0, 0, 1);
      final dt2 = DateTime.utc(2026, 12, 1, 23, 59, 59);

      final p1 = DailySchedule.generateDailyPuzzle(dt1);
      final p2 = DailySchedule.generateDailyPuzzle(dt2);

      expect(p1.id, equals(p2.id));
      expect(p1.seed, equals(p2.seed));
      expect(p1.difficulty, equals(p2.difficulty));
      expect(p1.clues, equals(p2.clues));
      expect(p1.solution, equals(p2.solution));
      expect(p1.rowTargets, equals(p2.rowTargets));
      expect(p1.colTargets, equals(p2.colTargets));
    });

    test('timezone offsets for same UTC day resolve to the same puzzle', () {
      // 2026-12-05T18:30:00Z == 2026-12-06T00:00:00+05:30
      // Constructing explicit equivalent UTC instants via offset math:
      final utcInstant = DateTime.utc(2026, 12, 5, 18, 30);
      final plus530AsUtc =
          DateTime.parse('2026-12-06T00:00:00+05:30').toUtc();
      final minus0800AsUtc =
          DateTime.parse('2026-12-05T10:30:00-08:00').toUtc();

      expect(
        DailySchedule.formatUtcDate(utcInstant),
        equals(DailySchedule.formatUtcDate(plus530AsUtc)),
      );
      expect(
        DailySchedule.formatUtcDate(utcInstant),
        equals(DailySchedule.formatUtcDate(minus0800AsUtc)),
      );

      final pA = DailySchedule.generateDailyPuzzle(plus530AsUtc);
      final pB = DailySchedule.generateDailyPuzzle(minus0800AsUtc);
      expect(pA.solution, equals(pB.solution));
      expect(pA.clues, equals(pB.clues));
    });

    test('rollover at 00:00:00 UTC produces new day number and puzzle', () {
      final beforeMidnight = DateTime.utc(2026, 11, 27, 23, 59, 59);
      final afterMidnight = DateTime.utc(2026, 11, 28, 0, 0, 0);

      final key1 = DailySchedule.formatUtcDate(beforeMidnight);
      final key2 = DailySchedule.formatUtcDate(afterMidnight);
      expect(key1, equals('2026-11-27'));
      expect(key2, equals('2026-11-28'));
      expect(DailySchedule.dayNumberForDateKey(key1), equals(1));
      expect(DailySchedule.dayNumberForDateKey(key2), equals(2));

      final p1 = DailySchedule.generateDailyPuzzle(beforeMidnight);
      final p2 = DailySchedule.generateDailyPuzzle(afterMidnight);
      expect(p1.id, isNot(equals(p2.id)));
      expect(p1.seed, isNot(equals(p2.seed)));
    });

    test('clock set prior to launch epoch clamps day number safely', () {
      expect(DailySchedule.dayNumberForDateKey('2026-11-20'), equals(1));
      final puzzle = DailySchedule.generateDailyPuzzleForDateKey('2026-11-20');
      expect(IndependentPuzzleVerifier.hasUniqueSolution(puzzle), isTrue);
    });
  });

  group('Share format and scoring', () {
    test('share text contains metadata and emoji grid with zero solution digits', () {
      final puzzle = DailySchedule.generateDailyPuzzleForDateKey('2026-11-27');
      // Pick one blank cell to mark as hinted.
      (int, int)? firstBlank;
      for (var r = 0; r < puzzle.size && firstBlank == null; r++) {
        for (var c = 0; c < puzzle.size; c++) {
          if (puzzle.clues[r][c] == null) {
            firstBlank = (r, c);
            break;
          }
        }
      }
      final share = DailySchedule.formatShareText(
        puzzle: puzzle,
        hintedCells: {firstBlank!},
        elapsedSeconds: 95,
        score: 295,
        dayNumber: 1,
        streak: 3,
      );

      expect(share, contains('MathGrid Daily #1'));
      expect(share, contains('01:35'));
      expect(share, contains('Streak: 3'));
      expect(share, contains('295 pts'));
      expect(share, contains('⬜'));
      expect(share, contains('🟩'));
      expect(share, contains('🟨'));
      // Verify no equation answer digits leaked in grid lines.
      final gridLines = share.split('\n').skip(2).join();
      expect(RegExp(r'[0-9]').hasMatch(gridLines), isFalse);
    });
  });
}
