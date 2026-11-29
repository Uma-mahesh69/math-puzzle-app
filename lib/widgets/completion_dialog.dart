import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:share_plus/share_plus.dart';

import '../theme/app_theme.dart';

class CompletionDialog extends StatelessWidget {
  const CompletionDialog({
    super.key,
    required this.puzzle,
    required this.isDaily,
    required this.dayNumber,
    required this.streak,
    required this.elapsedSeconds,
    required this.score,
    required this.hintedCells,
    required this.clockRollbackBlocked,
    required this.onShareLogged,
    this.onPlayNextPractice,
  });

  final MathGridPuzzle puzzle;
  final bool isDaily;
  final int? dayNumber;
  final int? streak;
  final int elapsedSeconds;
  final int score;
  final Set<(int, int)> hintedCells;
  final bool clockRollbackBlocked;
  final VoidCallback onShareLogged;
  final VoidCallback? onPlayNextPractice;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final shareText = DailySchedule.formatShareText(
      puzzle: puzzle,
      hintedCells: hintedCells,
      elapsedSeconds: elapsedSeconds,
      score: score,
      dayNumber: isDaily ? dayNumber : null,
      streak: isDaily ? streak : null,
    );

    final mins = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (elapsedSeconds % 60).toString().padLeft(2, '0');

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.check_circle, color: colors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isDaily ? 'Daily #$dayNumber Solved!' : 'Puzzle Solved!',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _statChip(colors, 'Time', '$mins:$secs'),
                _statChip(colors, 'Score', '$score pts'),
                if (isDaily && streak != null)
                  _statChip(colors, 'Streak', '$streak day${streak == 1 ? '' : 's'}'),
              ],
            ),
            if (clockRollbackBlocked) ...[
              const SizedBox(height: 10),
              Text(
                'Device clock appears earlier than a previous session; streak credit was not updated.',
                style: TextStyle(fontSize: 12, color: colors.hintInk),
              ),
            ],
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.border),
              ),
              child: Text(
                shareText,
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton.icon(
          onPressed: () async {
            onShareLogged();
            await SharePlus.instance.share(ShareParams(text: shareText));
          },
          icon: const Icon(Icons.share),
          label: const Text('Share'),
        ),
        if (onPlayNextPractice != null)
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              onPlayNextPractice!();
            },
            child: const Text('Next Puzzle'),
          )
        else
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
      ],
    );
  }

  Widget _statChip(AppColors colors, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.accentSoft,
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
            ),
          ),
        ],
      ),
    );
  }
}
