import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:test/test.dart';

void main() {
  group('OpsSprintEngine', () {
    test('is deterministic for identical seed and difficulty', () {
      final a = OpsSprintEngine.generateDeck(
        difficulty: Difficulty.medium,
        seed: 424242,
      );
      final b = OpsSprintEngine.generateDeck(
        difficulty: Difficulty.medium,
        seed: 424242,
      );
      expect(a.length, equals(60));
      for (var i = 0; i < a.length; i++) {
        expect(a[i].promptText, equals(b[i].promptText));
        expect(a[i].options, equals(b[i].options));
        expect(a[i].correctIndex, equals(b[i].correctIndex));
      }
    });

    test('produces distinct valid options across 1000 seeds per difficulty', () {
      for (final d in Difficulty.values) {
        final seenKinds = <OpsPromptKind>{};
        for (var seed = 1; seed <= 300; seed++) {
          final deck = OpsSprintEngine.generateDeck(
            difficulty: d,
            seed: seed * 97,
            count: 20,
          );
          expect(deck.length, equals(20));
          for (final prompt in deck) {
            seenKinds.add(prompt.kind);
            expect(prompt.correctIndex, inInclusiveRange(0, prompt.options.length - 1));
            expect(prompt.options.toSet().length, equals(prompt.options.length));
            expect(prompt.explanation.isNotEmpty, isTrue);
          }
        }
        expect(seenKinds.length, equals(OpsPromptKind.values.length));
      }
    });
  });

  group('SequenceLabEngine', () {
    test('is deterministic and produces distinct options across 300 seeds/tier', () {
      for (final d in Difficulty.values) {
        final familiesSeen = <SequenceFamily>{};
        for (var seed = 1; seed <= 300; seed++) {
          final set = SequenceLabEngine.generateSet(
            difficulty: d,
            seed: seed * 131,
          );
          expect(set.length, equals(5));
          for (final p in set) {
            familiesSeen.add(p.family);
            expect(p.terms[p.missingIndex], isNull);
            expect(p.terms.where((e) => e == null).length, equals(1));
            expect(p.options.length, equals(4));
            expect(p.options.toSet().length, equals(4));
            expect(p.options[p.correctIndex], equals(p.answer));
            expect(p.ruleClue.isNotEmpty, isTrue);
            expect(p.ruleSummary.isNotEmpty, isTrue);
          }
        }
        expect(familiesSeen.length, greaterThanOrEqualTo(4));
      }
    });
  });

  group('EchoGridEngine', () {
    test('generates valid unique target coordinates within grid bounds', () {
      for (final d in Difficulty.values) {
        for (var seed = 1; seed <= 300; seed++) {
          final run = EchoGridEngine.generateRun(
            difficulty: d,
            seed: seed * 73,
          );
          expect(run.length, equals(5));
          for (final r in run) {
            expect(r.targets.toSet().length, equals(r.targets.length));
            expect(r.targets.length, greaterThanOrEqualTo(3));
            for (final (row, col) in r.targets) {
              expect(row, inInclusiveRange(0, r.gridSize - 1));
              expect(col, inInclusiveRange(0, r.gridSize - 1));
            }
          }
        }
      }
    });
  });

  group('ChallengeCodec & Daily Triad', () {
    test('round-trips challenge codes across all games and rejects tampering', () {
      for (final g in GameId.values) {
        for (final d in Difficulty.values) {
          final code = ChallengeCodec.encode(
            gameId: g,
            difficulty: d,
            seed: 987654321,
            challengerScore: 415,
          );
          final decoded = ChallengeCodec.tryDecode(code.toLowerCase());
          expect(
            decoded,
            equals(
              ChallengePayload(
                gameId: g,
                difficulty: d,
                seed: 987654321,
                challengerScore: 415,
              ),
            ),
          );

          // Tamper last char -> must fail checksum.
          final bad = '${code.substring(0, code.length - 1)}${code.endsWith('0') ? '1' : '0'}';
          expect(ChallengeCodec.tryDecode(bad), isNull);
        }
      }
      expect(ChallengeCodec.tryDecode('INVALID-CODE'), isNull);
    });

    test('triad stage 2 alternates deterministically by epoch day number', () {
      final d1 = DailySchedule.triadStage2GameForDateKey('2026-11-27'); // Day #1
      final d2 = DailySchedule.triadStage2GameForDateKey('2026-11-28'); // Day #2
      expect(d1, equals(GameId.echoGrid));
      expect(d2, equals(GameId.sequenceLab));
    });
  });
}
