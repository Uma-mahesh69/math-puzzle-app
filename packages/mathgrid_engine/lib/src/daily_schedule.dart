import 'generator.dart';
import 'models.dart';
import 'prng.dart';

/// Manages deterministic UTC daily puzzles, day numbers, difficulty cadence,
/// scoring, and spoiler-free emoji share grids.
class DailySchedule {
  const DailySchedule._();

  /// Launch epoch: 2026-11-27 00:00:00 UTC corresponds to Daily #1.
  static final DateTime epochUtc = DateTime.utc(2026, 11, 27);

  static String formatUtcDate(DateTime dateTime) {
    final utc = dateTime.toUtc();
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseUtcDate(String dateKey) {
    final parts = dateKey.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid UTC date key: $dateKey');
    }
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static String previousUtcDateKey(String dateKey) {
    final dt = parseUtcDate(dateKey).subtract(const Duration(days: 1));
    return formatUtcDate(dt);
  }

  static int dayNumberForDateKey(String dateKey) {
    final dt = parseUtcDate(dateKey);
    final diff = dt.difference(epochUtc).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  static Duration timeUntilNextDailyUtc(DateTime now) {
    final utc = now.toUtc();
    final nextMidnight = DateTime.utc(utc.year, utc.month, utc.day + 1);
    return nextMidnight.difference(utc);
  }

  /// Deterministic weekly difficulty rotation shared globally on a UTC date.
  /// Mon/Thu: Easy, Tue/Fri/Sun: Medium, Wed/Sat: Hard.
  static Difficulty difficultyForDateKey(String dateKey) {
    final dt = parseUtcDate(dateKey);
    switch (dt.weekday) {
      case DateTime.monday:
      case DateTime.thursday:
        return Difficulty.easy;
      case DateTime.wednesday:
      case DateTime.saturday:
        return Difficulty.hard;
      case DateTime.tuesday:
      case DateTime.friday:
      case DateTime.sunday:
      default:
        return Difficulty.medium;
    }
  }

  /// Stage 2 of the Daily Triad alternates globally between Sequence Lab (even
  /// day numbers) and Echo Grid (odd day numbers).
  static GameId triadStage2GameForDateKey(String dateKey) {
    final dayNum = dayNumberForDateKey(dateKey);
    return dayNum.isEven ? GameId.sequenceLab : GameId.echoGrid;
  }

  /// Deterministic 31-bit seed for any game mode on [dateKey].
  /// Keeps `'v1:daily:<date>'` for MathGrid for backwards seed stability.
  static int dailySeedForGame(GameId gameId, String dateKey) {
    final key = gameId == GameId.mathGrid
        ? 'v1:daily:$dateKey'
        : 'v2:daily:${gameId.storageKey}:$dateKey';
    return fnv1a32(key) & 0x7FFFFFFF;
  }

  /// Builds a unified spoiler-free Triad share summary.
  static String formatTriadShareText({
    required int dayNumber,
    required int streak,
    required int totalScore,
    required int? sprintScore,
    required GameId stage2Game,
    required int? stage2Score,
    required int? mathGridScore,
  }) {
    final lines = <String>[
      'MindForge Daily Triad #$dayNumber ✅',
      '🔥 Streak: $streak | ⭐ Total: $totalScore pts',
      if (sprintScore != null) '⚡ Ops Sprint: $sprintScore pts',
      if (stage2Score != null) '🧠 ${stage2Game.title}: $stage2Score pts',
      if (mathGridScore != null) '🔢 MathGrid: $mathGridScore pts',
    ];
    return lines.join('\n');
  }

  /// Builds a clean spoiler-free scorecard for non-grid games or friend duels.
  static String formatGameShareText({
    required GameId gameId,
    required Difficulty difficulty,
    required int score,
    required int stars,
    required String detailLine,
    int? dayNumber,
    String? challengeCode,
  }) {
    final starIcons = '★' * stars + '☆' * (3 - stars);
    final header = dayNumber != null
        ? 'MindForge Daily #$dayNumber · ${gameId.title} (${difficulty.label})'
        : 'MindForge · ${gameId.title} (${difficulty.label})';
    final lines = <String>[
      header,
      '$starIcons · ⭐ $score pts · $detailLine',
      if (challengeCode != null) 'Beat my run: $challengeCode',
    ];
    return lines.join('\n');
  }

  static MathGridPuzzle generateDailyPuzzleForDateKey(
    String dateKey, {
    bool verifyIndependently = true,
  }) {
    final difficulty = difficultyForDateKey(dateKey);
    return PuzzleGenerator.generateFromKey(
      difficulty: difficulty,
      seedKey: 'v1:daily:$dateKey',
      id: 'daily:$dateKey',
      verifyIndependently: verifyIndependently,
    );
  }

  static MathGridPuzzle generateDailyPuzzle(
    DateTime now, {
    bool verifyIndependently = true,
  }) {
    return generateDailyPuzzleForDateKey(
      formatUtcDate(now),
      verifyIndependently: verifyIndependently,
    );
  }

  static int calculateScore({
    required Difficulty difficulty,
    required int elapsedSeconds,
    required int hintsUsed,
    required int mistakes,
  }) {
    final par = difficulty.parSeconds;
    final speedBonus = elapsedSeconds < par
        ? ((par - elapsedSeconds) * 150 ~/ par)
        : 0;
    final raw =
        difficulty.baseScore + speedBonus - (hintsUsed * 25) - (mistakes * 15);
    return raw < 50 ? 50 : raw;
  }

  /// Builds a spoiler-free share string (no solution numbers revealed).
  /// `⬜` = given clue, `🟩` = solved by player, `🟨` = revealed by hint.
  static String formatShareText({
    required MathGridPuzzle puzzle,
    required Set<(int, int)> hintedCells,
    required int elapsedSeconds,
    required int score,
    int? dayNumber,
    int? streak,
  }) {
    final mins = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (elapsedSeconds % 60).toString().padLeft(2, '0');

    final header = dayNumber != null
        ? 'MathGrid Daily #$dayNumber (${puzzle.difficulty.label})'
        : 'MathGrid Practice (${puzzle.difficulty.label})';

    final statsParts = <String>['⏱️ $mins:$secs'];
    if (streak != null && streak > 0) {
      statsParts.add('🔥 Streak: $streak');
    }
    statsParts.add('⭐ $score pts');

    final gridLines = <String>[];
    for (var r = 0; r < puzzle.size; r++) {
      final buf = StringBuffer();
      for (var c = 0; c < puzzle.size; c++) {
        if (puzzle.clues[r][c] != null) {
          buf.write('⬜');
        } else if (hintedCells.contains((r, c))) {
          buf.write('🟨');
        } else {
          buf.write('🟩');
        }
      }
      gridLines.add(buf.toString());
    }

    return '$header\n${statsParts.join(' | ')}\n${gridLines.join('\n')}';
  }
}
