import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../games/game_launcher.dart';
import '../games/game_registry.dart';
import '../theme/app_theme.dart';
import '../widgets/how_to_play_sheet.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final p = controller.progress;

    return ListView(
      key: const Key('games_list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Game Library',
          style: Theme.of(context)
              .textTheme
              .titleLarge
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          'Four distinct offline modes · Procedural & verified · Play anytime',
          style: TextStyle(fontSize: 13, color: colors.secondaryInk),
        ),
        const SizedBox(height: 14),
        for (final spec in GameRegistry.all) ...[
          _buildGameCard(
            context,
            colors: colors,
            spec: spec,
            played: p.totalPlayedForGame(spec.id),
            bestScore: p.bestScoreForGame(spec.id),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildGameCard(
    BuildContext context, {
    required AppColors colors,
    required GameSpec spec,
    required int played,
    required int? bestScore,
  }) {
    final (ink, fill) = colors.pillarPalette(spec.id.pillar);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(spec.icon, color: ink, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              spec.title,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: fill,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              spec.id.pillar.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${spec.durationLabel} · Played: $played${bestScore != null ? ' · Best: $bestScore pts' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.secondaryInk,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'How to Play ${spec.title}',
                  onPressed: () => showHowToPlaySheet(context, spec.id),
                  icon: const Icon(Icons.help_outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              spec.subtitle,
              style: TextStyle(fontSize: 13.5, color: colors.primaryInk),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final d in Difficulty.values) ...[
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        onPressed: () => GameLauncher.launchGame(
                          context,
                          controller: controller,
                          gameId: spec.id,
                          difficulty: d,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(d.label),
                        ),
                      ),
                    ),
                  ),
                  if (d != Difficulty.hard) const SizedBox(width: 8),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
