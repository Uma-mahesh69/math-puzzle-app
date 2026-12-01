import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/game_controller.dart';
import '../models/player_progress.dart';
import '../theme/app_theme.dart';

class GameResultDialog extends StatelessWidget {
  const GameResultDialog({
    super.key,
    required this.controller,
    required this.gameId,
    required this.difficulty,
    required this.puzzleId,
    required this.score,
    required this.stars,
    required this.xpEarned,
    required this.leveledUp,
    required this.newLevel,
    required this.newRankTitle,
    required this.unlockedMilestones,
    required this.shareText,
    required this.statChips,
    this.challengeCode,
    this.challengerTargetScore,
    this.extraContent,
    this.isDaily = false,
    this.dayNumber,
    this.streak,
    this.completedTriadNow = false,
    this.clockRollbackBlocked = false,
    this.onContinueTriad,
    this.onPlayAgain,
  });

  final GameController controller;
  final GameId gameId;
  final Difficulty difficulty;
  final String puzzleId;
  final int score;
  final int stars;
  final int xpEarned;
  final bool leveledUp;
  final int newLevel;
  final String newRankTitle;
  final List<String> unlockedMilestones;
  final String shareText;
  final List<(String label, String value)> statChips;
  final String? challengeCode;
  final int? challengerTargetScore;
  final Widget? extraContent;
  final bool isDaily;
  final int? dayNumber;
  final int? streak;
  final bool completedTriadNow;
  final bool clockRollbackBlocked;
  final VoidCallback? onContinueTriad;
  final VoidCallback? onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (pillarInk, pillarFill) = colors.pillarPalette(gameId.pillar);

    final nextTriad = controller.nextPendingTriadStage;
    final showContinueTriad =
        onContinueTriad != null && nextTriad != null && !completedTriadNow;

    final duelWon = challengerTargetScore != null && score > challengerTargetScore!;
    final duelTie = challengerTargetScore != null && score == challengerTargetScore!;

    final headline = completedTriadNow
        ? 'Daily Triad Complete!'
        : (isDaily && dayNumber != null
            ? 'Daily #$dayNumber · ${gameId.title}'
            : '${gameId.title} Complete!');

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            completedTriadNow ? Icons.workspace_premium : Icons.check_circle,
            color: pillarInk,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              headline,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (var i = 0; i < 3; i++)
                  Icon(
                    i < stars ? Icons.star_rounded : Icons.star_border_rounded,
                    color: i < stars ? colors.hintInk : colors.border,
                    size: 26,
                  ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: pillarFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '+$xpEarned XP',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: pillarInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            if (leveledUp) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.hintFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Rank Up! Level $newLevel · $newRankTitle',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: colors.hintInk,
                  ),
                ),
              ),
            ],
            if (challengerTargetScore != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: duelWon
                      ? colors.accentSoft
                      : (duelTie ? colors.hintFill : colors.errorFill),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  duelWon
                      ? 'Challenge Won! You scored $score vs. Friend $challengerTargetScore (+${score - challengerTargetScore!})'
                      : (duelTie
                          ? 'Exact Tie! Both scored $score pts on the identical seed.'
                          : 'Friend Leads: $challengerTargetScore vs. Your $score. Replay or try a new seed!'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                    color: duelWon
                        ? colors.accent
                        : (duelTie ? colors.hintInk : colors.errorInk),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final (label, val) in statChips)
                  _chip(colors, pillarFill, label, val),
                if (isDaily && streak != null && streak! > 0)
                  _chip(colors, colors.hintFill, 'Streak', '$streak d'),
              ],
            ),
            if (unlockedMilestones.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final id in unlockedMilestones)
                _milestoneBadge(colors, id),
            ],
            if (clockRollbackBlocked) ...[
              const SizedBox(height: 10),
              Text(
                'Device clock appears earlier than a previous session; streak credit was not updated.',
                style: TextStyle(fontSize: 12, color: colors.hintInk),
              ),
            ],
            if (extraContent != null) ...[
              const SizedBox(height: 12),
              extraContent!,
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                shareText,
                style: const TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ),
            if (challengeCode != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: challengeCode!));
                  controller.analytics.logChallengeCreated(
                    gameId: gameId.storageKey,
                    difficulty: difficulty.name,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Challenge code copied: $challengeCode'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.bolt_rounded, size: 18),
                label: Text('Copy Duel Code · $challengeCode'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () async {
            controller.analytics.logShareTapped(
              puzzleId: puzzleId,
              shareMethod: 'system_share',
            );
            await SharePlus.instance.share(ShareParams(text: shareText));
          },
          icon: const Icon(Icons.share),
          label: const Text('Share'),
        ),
        if (showContinueTriad)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              onContinueTriad!();
            },
            child: Text('Next: ${nextTriad.title}'),
          )
        else if (onPlayAgain != null)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              onPlayAgain!();
            },
            child: const Text('Play Again'),
          )
        else
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
      ],
    );
  }

  Widget _chip(AppColors colors, Color fill, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: colors.secondaryInk),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: colors.primaryInk,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _milestoneBadge(AppColors colors, String id) {
    final def = MilestoneCatalog.all.where((m) => m.id == id).firstOrNull;
    if (def == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.emoji_events_rounded, size: 18, color: colors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Milestone Unlocked: ${def.title}',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: colors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
