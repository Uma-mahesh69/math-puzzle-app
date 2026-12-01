import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../games/game_registry.dart';
import '../models/player_progress.dart';
import '../theme/app_theme.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final p = controller.progress;
    final lvl = p.levelInfo;
    final streak = controller.effectiveStreak;

    return ListView(
      key: const Key('progress_list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildRankCard(context, colors, lvl, p.xp, streak, p),
        const SizedBox(height: 14),
        _buildSkillMasteryCard(context, colors, p),
        const SizedBox(height: 14),
        _buildSevenDayStrip(context, colors, p),
        const SizedBox(height: 14),
        _buildPersonalBestsCard(context, colors, p),
        const SizedBox(height: 14),
        _buildMilestonesCard(context, colors, p),
      ],
    );
  }

  Widget _buildRankCard(
    BuildContext context,
    AppColors colors,
    ({
      int level,
      int currentIntoLevel,
      int nextLevelRequirement,
      String rankTitle,
    }) lvl,
    int totalXp,
    int streak,
    PlayerProgress p,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: colors.accentSoft,
                  child: Text(
                    '${lvl.level}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: colors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Level ${lvl.level} · ${lvl.rankTitle}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '$totalXp Total XP · ${p.totalRunsCompleted} Runs Completed',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.secondaryInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (lvl.currentIntoLevel / lvl.nextLevelRequirement)
                    .clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: colors.givenTile,
                color: colors.accent,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _miniStat(colors, 'Streak', '$streak d')),
                const SizedBox(width: 8),
                Expanded(
                    child: _miniStat(colors, 'Best Streak', '${p.bestStreak} d')),
                const SizedBox(width: 8),
                Expanded(
                  child: _miniStat(
                    colors,
                    'Triads',
                    '${p.completedTriadDates.length}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(AppColors colors, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11.5, color: colors.secondaryInk),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillMasteryCard(
    BuildContext context,
    AppColors colors,
    PlayerProgress p,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '4-Skill Mastery',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'In-game skill calibration across your four cognitive pillars.',
              style: TextStyle(fontSize: 12.5, color: colors.secondaryInk),
            ),
            const SizedBox(height: 14),
            for (final pillar in SkillPillar.values) ...[
              _skillBar(colors, pillar, p.skillFor(pillar)),
              if (pillar != SkillPillar.memory) const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Widget _skillBar(AppColors colors, SkillPillar pillar, int value) {
    final (ink, fill) = colors.pillarPalette(pillar);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              pillar.label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
            ),
            const Spacer(),
            Text(
              value == 0 ? 'Unranked' : '$value / 100',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: value == 0 ? colors.secondaryInk : ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: (value / 100).clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: fill,
            color: ink,
          ),
        ),
      ],
    );
  }

  Widget _buildSevenDayStrip(
    BuildContext context,
    AppColors colors,
    PlayerProgress p,
  ) {
    final today = controller.todayUtcKey;
    final todayDt = DailySchedule.parseUtcDate(today);
    final days = [
      for (var offset = 6; offset >= 0; offset--)
        todayDt.subtract(Duration(days: offset)),
    ];
    const weekdayShort = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Last 7 Days (UTC)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final dt in days)
                  Builder(builder: (_) {
                    final key = DailySchedule.formatUtcDate(dt);
                    final active = p.activeUtcDates.contains(key);
                    final triad = p.completedTriadDates.contains(key);
                    return Column(
                      children: [
                        Text(
                          weekdayShort[dt.weekday - 1],
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colors.secondaryInk,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: triad
                                ? colors.accent
                                : (active
                                    ? colors.accentSoft
                                    : colors.givenTile),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Icon(
                              triad
                                  ? Icons.workspace_premium
                                  : (active ? Icons.check : Icons.remove),
                              size: 16,
                              color: triad
                                  ? Colors.white
                                  : (active
                                      ? colors.accent
                                      : colors.secondaryInk),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalBestsCard(
    BuildContext context,
    AppColors colors,
    PlayerProgress p,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Bests',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final spec in GameRegistry.all) ...[
              Row(
                children: [
                  Icon(
                    spec.icon,
                    size: 18,
                    color: colors.pillarPalette(spec.id.pillar).$1,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      spec.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    'Played: ${p.totalPlayedForGame(spec.id)}',
                    style: TextStyle(fontSize: 12, color: colors.secondaryInk),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    p.bestScoreForGame(spec.id) != null
                        ? '${p.bestScoreForGame(spec.id)} pts'
                        : '—',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              if (spec != GameRegistry.all.last) const Divider(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMilestonesCard(
    BuildContext context,
    AppColors colors,
    PlayerProgress p,
  ) {
    final unlockedCount = p.unlockedMilestones.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Milestones ($unlockedCount/${MilestoneCatalog.all.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            for (final m in MilestoneCatalog.all) ...[
              Builder(builder: (_) {
                final unlocked = p.unlockedMilestones.contains(m.id);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        unlocked
                            ? Icons.emoji_events_rounded
                            : Icons.lock_outline,
                        size: 20,
                        color: unlocked ? colors.accent : colors.secondaryInk,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: unlocked
                                    ? colors.primaryInk
                                    : colors.secondaryInk,
                              ),
                            ),
                            Text(
                              m.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.secondaryInk,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
