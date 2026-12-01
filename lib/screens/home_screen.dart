import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import 'puzzle_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.refreshUtcClock());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final mins = (d.inMinutes % 60).toString().padLeft(2, '0');
    return '${hours}h ${mins}m';
  }

  void _openDailyPuzzle({required bool yesterdayReadOnly}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PuzzleScreen(
          controller: widget.controller,
          mode: yesterdayReadOnly
              ? PuzzleLaunchMode.yesterdayReadOnly
              : PuzzleLaunchMode.daily,
        ),
      ),
    );
  }

  void _openPractice(Difficulty difficulty) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PuzzleScreen(
          controller: widget.controller,
          mode: PuzzleLaunchMode.practice,
          practiceDifficulty: difficulty,
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final colors = AppColors.of(context);
    final p = ctrl.progress;
    final streak = ctrl.effectiveStreak;
    final dailySolved = ctrl.isTodayDailyCompleted;
    final inProgress = ctrl.hasTodayDailyInProgress;

    final recommendedDifficulty = p.practiceSolvedFor(Difficulty.easy) >= 3
        ? (p.practiceSolvedFor(Difficulty.medium) >= 3
            ? Difficulty.hard
            : Difficulty.medium)
        : Difficulty.easy;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MathGrid Daily',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colors.hintFill,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department,
                    size: 16, color: colors.hintInk),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: colors.hintInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _buildDailyHeroCard(
              context,
              colors: colors,
              dayNumber: ctrl.todayDayNumber,
              difficulty: ctrl.todayDifficulty,
              dailySolved: dailySolved,
              inProgress: inProgress,
              isNewPlayer:
                  p.completedDailyDates.isEmpty && p.totalPracticeSolved == 0,
              countdown: _formatCountdown(ctrl.timeUntilNextDaily),
            ),
            const SizedBox(height: 14),
            _buildStatsRow(colors, ctrl),
            const SizedBox(height: 20),
            Text(
              'Unlimited Practice',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Offline procedural puzzles · Guaranteed unique solution',
              style: TextStyle(fontSize: 13, color: colors.secondaryInk),
            ),
            const SizedBox(height: 10),
            for (final d in Difficulty.values) ...[
              _buildDifficultyCard(
                context,
                colors: colors,
                difficulty: d,
                solved: p.practiceSolvedFor(d),
                bestScore: p.bestScoreFor(d),
                bestTime: p.bestTimeFor(d),
                isRecommended: d == recommendedDifficulty,
              ),
              const SizedBox(height: 10),
            ],
            if (!p.isAdFree) ...[
              const SizedBox(height: 6),
              Card(
                color: colors.accentSoft,
                child: ListTile(
                  leading: Icon(Icons.workspace_premium, color: colors.accent),
                  title: const Text(
                    'Go Ad-Free & Unlock Unlimited Hints',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'One-time ${ctrl.billing.displayPrice} purchase · Restore anytime',
                    style: TextStyle(color: colors.secondaryInk),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openSettings,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDailyHeroCard(
    BuildContext context, {
    required AppColors colors,
    required int dayNumber,
    required Difficulty difficulty,
    required bool dailySolved,
    required bool inProgress,
    required bool isNewPlayer,
    required String countdown,
  }) {
    final ctaLabel = dailySolved
        ? 'View & Share Result'
        : (inProgress ? 'Continue Daily #$dayNumber' : 'Play Daily #$dayNumber');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'DAILY #$dayNumber · ${difficulty.label.toUpperCase()} (${difficulty.size}×${difficulty.size})',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colors.accent,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Next in $countdown',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.secondaryInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              dailySolved
                  ? 'Today’s puzzle is complete!'
                  : 'One shared grid for everyone today.',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Resets daily at 00:00 UTC · Available offline',
              style: TextStyle(fontSize: 13, color: colors.secondaryInk),
            ),
            if (isNewPlayer &&
                !dailySolved &&
                !inProgress &&
                difficulty == Difficulty.hard) ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.hintFill,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Tip: Today is a 5×5 Hard grid. New to MathGrid? Try Easy Practice below to warm up first!',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.hintInk,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () => _openDailyPuzzle(yesterdayReadOnly: false),
                icon: Icon(dailySolved ? Icons.share : Icons.play_arrow_rounded),
                label: Text(ctaLabel),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _openDailyPuzzle(yesterdayReadOnly: true),
                icon: const Icon(Icons.history, size: 18),
                label: const Text('View Yesterday’s Puzzle (Read-Only)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(AppColors colors, GameController ctrl) {
    final p = ctrl.progress;
    return Row(
      children: [
        Expanded(
          child: _statBox(
            colors,
            'Daily Solved',
            '${p.completedDailyDates.length}',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _statBox(
            colors,
            'Best Streak',
            '${p.bestStreak}',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _statBox(
            colors,
            'Total Score',
            '${p.totalScore}',
          ),
        ),
      ],
    );
  }

  Widget _statBox(AppColors colors, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: colors.primaryInk,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: colors.secondaryInk),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyCard(
    BuildContext context, {
    required AppColors colors,
    required Difficulty difficulty,
    required int solved,
    required int? bestScore,
    required int? bestTime,
    required bool isRecommended,
  }) {
    final opsText = difficulty.allowedOperators.map((o) => o.symbol).join(' ');
    final details = [
      '${difficulty.size}×${difficulty.size} grid ($opsText)',
      'Solved: $solved',
      if (bestScore != null) 'Best: $bestScore pts',
      if (bestTime != null) 'Fastest: ${bestTime}s',
    ].join(' · ');

    return Card(
      child: InkWell(
        onTap: () => _openPractice(difficulty),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          difficulty.label,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (isRecommended) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accentSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Suggested',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: colors.accent,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      details,
                      style:
                          TextStyle(fontSize: 12.5, color: colors.secondaryInk),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.play_circle_fill, size: 32, color: colors.accent),
            ],
          ),
        ),
      ),
    );
  }
}
