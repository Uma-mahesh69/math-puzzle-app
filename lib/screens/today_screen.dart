import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/game_controller.dart';
import '../games/game_launcher.dart';
import '../games/game_registry.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.controller,
    required this.onOpenGamesTab,
  });

  final GameController controller;
  final VoidCallback onOpenGamesTab;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    final hours = d.inHours.toString().padLeft(2, '0');
    final mins = (d.inMinutes % 60).toString().padLeft(2, '0');
    return '${hours}h ${mins}m';
  }

  Future<void> _showChallengeCodeDialog() async {
    final ctrl = TextEditingController();
    String? errorMsg;

    final payload = await showDialog<ChallengePayload>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text(
            'Enter Challenge Code',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Paste an offline MindForge code (e.g. MF1-SPR-M-...) from a friend to play their exact puzzle seed.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Challenge Code',
                  hintText: 'MF1-...',
                  errorText: errorMsg,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final decoded = ChallengeCodec.tryDecode(ctrl.text);
                if (decoded == null) {
                  setDialogState(() {
                    errorMsg = 'Invalid code. Check all characters and dashes.';
                  });
                  return;
                }
                Navigator.of(context).pop(decoded);
              },
              child: const Text('Play Duel'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();

    if (payload != null && mounted) {
      await GameLauncher.launchChallengeCode(
        context,
        controller: widget.controller,
        payload: payload,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final colors = AppColors.of(context);
    final p = ctrl.progress;
    final lvl = p.levelInfo;
    final triad = ctrl.todayTriadState;
    final stage2Game = ctrl.todayTriadStage2Game;
    final nextStage = ctrl.nextPendingTriadStage;
    final triadComplete = ctrl.isTodayTriadComplete;
    final doneCount = triad.completedStagesCount(stage2Game);

    return ListView(
      key: const Key('today_list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _buildRankStrip(context, colors, lvl),
        const SizedBox(height: 12),
        _buildTriadHeroCard(
          context,
          colors: colors,
          dayNumber: ctrl.todayDayNumber,
          countdown: _formatCountdown(ctrl.timeUntilNextDaily),
          stage2Game: stage2Game,
          doneCount: doneCount,
          triadComplete: triadComplete,
          nextStage: nextStage,
          stageScores: triad.stageScores,
          totalScore: triad.totalTriadScore,
        ),
        const SizedBox(height: 14),
        _buildChallengeCard(context, colors),
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(
              'All Today’s Challenges',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            TextButton(
              onPressed: widget.onOpenGamesTab,
              child: const Text('Practice Library →'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        _buildDailyModeGrid(context, colors, triad.stageScores),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => GameLauncher.launchGame(
              context,
              controller: ctrl,
              gameId: GameId.mathGrid,
              difficulty: ctrl.todayDifficulty,
              yesterdayReadOnly: true,
            ),
            icon: const Icon(Icons.history, size: 18),
            label: const Text('View Yesterday’s MathGrid (Read-Only)'),
          ),
        ),
        if (!p.isAdFree) ...[
          const SizedBox(height: 6),
          Card(
            color: colors.accentSoft,
            child: ListTile(
              leading: Icon(Icons.workspace_premium, color: colors.accent),
              title: const Text(
                'MindForge Pro · Ad-Free & Unlimited Hints',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'One-time ${ctrl.billing.displayPrice} · No subscriptions',
                style: TextStyle(color: colors.secondaryInk),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(controller: ctrl),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRankStrip(
    BuildContext context,
    AppColors colors,
    ({
      int level,
      int currentIntoLevel,
      int nextLevelRequirement,
      String rankTitle,
    }) lvl,
  ) {
    final ratio = (lvl.currentIntoLevel / lvl.nextLevelRequirement)
        .clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Lv.${lvl.level} · ${lvl.rankTitle}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colors.accent,
                  ),
                ),
              ),
              Text(
                '${lvl.currentIntoLevel}/${lvl.nextLevelRequirement} XP',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: colors.secondaryInk,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: colors.givenTile,
              color: colors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTriadHeroCard(
    BuildContext context, {
    required AppColors colors,
    required int dayNumber,
    required String countdown,
    required GameId stage2Game,
    required int doneCount,
    required bool triadComplete,
    required GameId? nextStage,
    required Map<String, int> stageScores,
    required int totalScore,
  }) {
    final ctrl = widget.controller;
    final stages = [
      (
        game: GameId.opsSprint,
        label: '1. Ops Sprint (45s Warm-Up)',
        done: stageScores.containsKey(GameId.opsSprint.storageKey),
        score: stageScores[GameId.opsSprint.storageKey],
      ),
      (
        game: stage2Game,
        label: '2. ${stage2Game.title} (${stage2Game.pillar.label})',
        done: stageScores.containsKey(stage2Game.storageKey),
        score: stageScores[stage2Game.storageKey],
      ),
      (
        game: GameId.mathGrid,
        label: '3. MathGrid (${ctrl.todayDifficulty.label})',
        done: stageScores.containsKey(GameId.mathGrid.storageKey),
        score: stageScores[GameId.mathGrid.storageKey],
      ),
    ];

    final ctaText = triadComplete
        ? 'Share Daily Triad Result'
        : (doneCount == 0
            ? 'Start Daily Triad'
            : 'Continue Triad · ${nextStage!.title}');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colors.accentSoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'DAILY TRIAD #$dayNumber · $doneCount/3',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colors.accent,
                    ),
                  ),
                ),
                Text(
                  'Resets in $countdown',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.secondaryInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              triadComplete
                  ? 'Today’s 3-Part Brain Workout Complete!'
                  : 'Your 5-minute daily mind circuit.',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            for (final s in stages) ...[
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => GameLauncher.launchGame(
                  context,
                  controller: ctrl,
                  gameId: s.game,
                  difficulty: s.game == GameId.mathGrid
                      ? ctrl.todayDifficulty
                      : Difficulty.medium,
                  isDaily: true,
                  isTriadStage: true,
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        s.done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: s.done ? colors.accent : colors.secondaryInk,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: s.done
                                ? colors.primaryInk
                                : colors.secondaryInk,
                          ),
                        ),
                      ),
                      if (s.score != null)
                        Text(
                          '${s.score} pts',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: colors.accent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        )
                      else
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 20,
                          color: colors.secondaryInk,
                        ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: () {
                  if (triadComplete) {
                    final text = DailySchedule.formatTriadShareText(
                      dayNumber: dayNumber,
                      streak: ctrl.effectiveStreak,
                      totalScore: totalScore,
                      sprintScore: stageScores[GameId.opsSprint.storageKey],
                      stage2Game: stage2Game,
                      stage2Score: stageScores[stage2Game.storageKey],
                      mathGridScore: stageScores[GameId.mathGrid.storageKey],
                    );
                    ctrl.analytics.logShareTapped(
                      puzzleId: 'triad:${ctrl.todayUtcKey}',
                      shareMethod: 'system_share',
                    );
                    SharePlus.instance.share(ShareParams(text: text));
                  } else if (nextStage != null) {
                    GameLauncher.launchGame(
                      context,
                      controller: ctrl,
                      gameId: nextStage,
                      difficulty: nextStage == GameId.mathGrid
                          ? ctrl.todayDifficulty
                          : Difficulty.medium,
                      isDaily: true,
                      isTriadStage: true,
                    );
                  }
                },
                icon: Icon(
                  triadComplete ? Icons.share : Icons.play_arrow_rounded,
                ),
                label: FittedBox(fit: BoxFit.scaleDown, child: Text(ctaText)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeCard(BuildContext context, AppColors colors) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: _showChallengeCodeDialog,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.hintFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.group_outlined, color: colors.hintInk),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Offline Friend Duel',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Have an MF1-... code? Play the exact same seed.',
                      style:
                          TextStyle(fontSize: 12.5, color: colors.secondaryInk),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyModeGrid(
    BuildContext context,
    AppColors colors,
    Map<String, int> stageScores,
  ) {
    final ctrl = widget.controller;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = constraints.maxWidth >= 340;
        final cardWidth =
            twoCol ? (constraints.maxWidth - 10) / 2 : constraints.maxWidth;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final spec in GameRegistry.all)
              SizedBox(
                width: cardWidth,
                child: _dailyMiniTile(
                  context,
                  colors,
                  spec,
                  done: stageScores.containsKey(spec.id.storageKey),
                  score: stageScores[spec.id.storageKey],
                  onTap: () => GameLauncher.launchGame(
                    context,
                    controller: ctrl,
                    gameId: spec.id,
                    difficulty: spec.id == GameId.mathGrid
                        ? ctrl.todayDifficulty
                        : Difficulty.medium,
                    isDaily: true,
                    isTriadStage: ctrl.todayTriadOrder.contains(spec.id),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _dailyMiniTile(
    BuildContext context,
    AppColors colors,
    GameSpec spec, {
    required bool done,
    required int? score,
    required VoidCallback onTap,
  }) {
    final (ink, fill) = colors.pillarPalette(spec.id.pillar);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(spec.icon, size: 18, color: ink),
                  ),
                  const Spacer(),
                  if (done)
                    Icon(Icons.check_circle, size: 18, color: colors.accent),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                spec.title,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                score != null
                    ? 'Today: $score pts'
                    : '${spec.id.pillar.label} · ${spec.durationLabel}',
                style: TextStyle(fontSize: 12, color: colors.secondaryInk),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
