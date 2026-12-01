import 'models.dart';

class ChallengePayload {
  const ChallengePayload({
    required this.gameId,
    required this.difficulty,
    required this.seed,
    required this.challengerScore,
  });

  final GameId gameId;
  final Difficulty difficulty;
  final int seed;
  final int challengerScore;

  @override
  bool operator ==(Object other) =>
      other is ChallengePayload &&
      other.gameId == gameId &&
      other.difficulty == difficulty &&
      other.seed == seed &&
      other.challengerScore == challengerScore;

  @override
  int get hashCode => Object.hash(gameId, difficulty, seed, challengerScore);
}

/// Encodes and decodes deterministic offline friend challenge codes:
/// `MF1-<GAME>-<DIFF>-<SEED36>-<SCORE36>-<CHK>`
class ChallengeCodec {
  const ChallengeCodec._();

  static const _prefix = 'MF1';

  static String encode({
    required GameId gameId,
    required Difficulty difficulty,
    required int seed,
    required int challengerScore,
  }) {
    final safeSeed = seed & 0x7FFFFFFF;
    final safeScore = challengerScore < 0 ? 0 : challengerScore;
    final diffCode = switch (difficulty) {
      Difficulty.easy => 'E',
      Difficulty.medium => 'M',
      Difficulty.hard => 'H',
    };
    final seed36 = safeSeed.toRadixString(36).toUpperCase();
    final score36 = safeScore.toRadixString(36).toUpperCase();
    final body = '$_prefix-${gameId.shortCode}-$diffCode-$seed36-$score36';
    final chk = _checksumChar(body);
    return '$body-$chk';
  }

  static ChallengePayload? tryDecode(String raw) {
    final cleaned = raw.trim().toUpperCase();
    final parts = cleaned.split('-');
    if (parts.length != 6) return null;
    if (parts[0] != _prefix) return null;

    final game = GameId.fromShortCode(parts[1]);
    if (game == null) return null;

    final difficulty = switch (parts[2]) {
      'E' => Difficulty.easy,
      'M' => Difficulty.medium,
      'H' => Difficulty.hard,
      _ => null,
    };
    if (difficulty == null) return null;

    final seed = int.tryParse(parts[3], radix: 36);
    final score = int.tryParse(parts[4], radix: 36);
    if (seed == null || score == null || seed < 0 || score < 0) return null;

    final body = parts.sublist(0, 5).join('-');
    if (parts[5] != _checksumChar(body)) return null;

    return ChallengePayload(
      gameId: game,
      difficulty: difficulty,
      seed: seed,
      challengerScore: score,
    );
  }

  static String _checksumChar(String body) {
    var acc = 7;
    for (final unit in body.codeUnits) {
      acc = (acc * 31 + unit) % 36;
    }
    return acc.toRadixString(36).toUpperCase();
  }
}
