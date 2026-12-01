import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/game_result_dialog.dart';
import '../widgets/how_to_play_sheet.dart';

class EchoGridScreen extends StatefulWidget {
  const EchoGridScreen({
    super.key,
    required this.controller,
    required this.difficulty,
    required this.seed,
    this.isDaily = false,
    this.partOfTriad = false,
    this.challengeTargetScore,
    this.onContinueTriad,
  });

  final GameController controller;
  final Difficulty difficulty;
  final int seed;
  final bool isDaily;
  final bool partOfTriad;
  final int? challengeTargetScore;
  final VoidCallback? onContinueTriad;

  @override
  State<EchoGridScreen> createState() => _EchoGridScreenState();
}

class _EchoGridScreenState extends State<EchoGridScreen> {
  late List<EchoGridRound> _rounds;
  late int _activeSeed;
  int _roundIndex = 0;
  int _roundsCleared = 0;
  int _shields = 3;
  int _hintsUsed = 0;
  int _elapsedSeconds = 0;
  bool _studying = true;
  bool _peeking = false;
  bool _hintLoading = false;
  bool _finished = false;

  final List<(int, int)> _foundTargets = [];
  (int, int)? _wrongFlashCell;
  Timer? _studyTimer;
  Timer? _clockTimer;

  String get _puzzleId => widget.isDaily
      ? 'daily:echo_grid:${widget.controller.todayUtcKey}'
      : 'practice:echo_grid:$_activeSeed';

  @override
  void initState() {
    super.initState();
    _startRun(seed: widget.seed);
  }

  void _startRun({required int seed}) {
    _studyTimer?.cancel();
    _clockTimer?.cancel();
    _activeSeed = seed;
    _rounds = EchoGridEngine.generateRun(
      difficulty: widget.difficulty,
      seed: _activeSeed,
      rounds: 5,
    );
    _roundIndex = 0;
    _roundsCleared = 0;
    _shields = 3;
    _hintsUsed = 0;
    _elapsedSeconds = 0;
    _peeking = false;
    _hintLoading = false;
    _finished = false;

    unawaited(
      widget.controller.analytics.logPuzzleStart(
        gameId: GameId.echoGrid.storageKey,
        puzzleType: widget.isDaily ? 'daily' : 'practice',
        difficulty: widget.difficulty.name,
        puzzleId: _puzzleId,
      ),
    );

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      setState(() => _elapsedSeconds++);
    });

    _beginRound();
  }

  void _beginRound() {
    _studyTimer?.cancel();
    setState(() {
      _foundTargets.clear();
      _wrongFlashCell = null;
      _studying = true;
      _peeking = false;
    });

    final round = _rounds[_roundIndex];
    _studyTimer = Timer(Duration(milliseconds: round.studyMillis), () {
      if (!mounted || _finished) return;
      setState(() {
        _studying = false;
      });
    });
  }

  Future<void> _onTileTap(int r, int c) async {
    if (_studying || _peeking || _finished) return;
    final round = _rounds[_roundIndex];
    final coord = (r, c);
    if (_foundTargets.contains(coord)) return;

    final p = widget.controller.progress;
    final isExpected = round.kind == EchoRoundKind.ordered
        ? round.targets[_foundTargets.length] == coord
        : round.targets.contains(coord);

    if (isExpected) {
      unawaited(
        widget.controller.feedback
            .tap(sound: p.soundEnabled, haptics: p.hapticsEnabled),
      );
      setState(() {
        _foundTargets.add(coord);
        _wrongFlashCell = null;
      });

      if (_foundTargets.length >= round.targets.length) {
        _roundsCleared++;
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted || _finished) return;
        if (_roundIndex + 1 < _rounds.length) {
          setState(() => _roundIndex++);
          _beginRound();
        } else {
          await _finishRun();
        }
      }
      return;
    }

    // Wrong cell tapped
    unawaited(
      widget.controller.feedback
          .error(sound: p.soundEnabled, haptics: p.hapticsEnabled),
    );
    setState(() {
      _shields--;
      _wrongFlashCell = coord;
    });

    if (_shields <= 0) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (mounted) await _finishRun();
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) {
      setState(() => _wrongFlashCell = null);
    }
  }

  Future<void> _onQuickPeek() async {
    if (_studying || _peeking || _hintLoading || _finished) return;
    setState(() => _hintLoading = true);
    final granted = await widget.controller.requestHint(
      puzzleId: _puzzleId,
      hintNumber: _hintsUsed + 1,
    );
    if (!mounted) return;
    setState(() => _hintLoading = false);

    if (!granted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
            content: Text(
              'Quick Peek unavailable offline or ad not ready. Unlock unlimited hints in Settings.',
            ),
          ),
        );
      return;
    }

    setState(() {
      _hintsUsed++;
      _peeking = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    if (mounted) {
      setState(() => _peeking = false);
    }
  }

  Future<void> _finishRun() async {
    if (_finished) return;
    _studyTimer?.cancel();
    _clockTimer?.cancel();
    setState(() => _finished = true);

    final ctrl = widget.controller;
    final p = ctrl.progress;
    unawaited(
      ctrl.feedback.success(sound: p.soundEnabled, haptics: p.hapticsEnabled),
    );

    final score = EchoGridEngine.calculateScore(
      difficulty: widget.difficulty,
      roundsCleared: _roundsCleared,
      shieldsRemaining: _shields.clamp(0, 3),
      hintsUsed: _hintsUsed,
      elapsedSeconds: _elapsedSeconds,
    );
    final stars = EchoGridEngine.calculateStars(
      roundsCleared: _roundsCleared,
      totalRounds: _rounds.length,
      shieldsRemaining: _shields.clamp(0, 3),
      hintsUsed: _hintsUsed,
    );
    final challengeCode = ChallengeCodec.encode(
      gameId: GameId.echoGrid,
      difficulty: widget.difficulty,
      seed: _activeSeed,
      challengerScore: score,
    );

    final outcome = await ctrl.recordCompletedRun(
      gameId: GameId.echoGrid,
      difficulty: widget.difficulty,
      puzzleId: _puzzleId,
      score: score,
      stars: stars,
      elapsedSeconds: _elapsedSeconds,
      hintsUsed: _hintsUsed,
      isDaily: widget.isDaily,
      isTriadStage: widget.partOfTriad,
      isChallenge: widget.challengeTargetScore != null,
      wonChallenge: widget.challengeTargetScore != null &&
          score > widget.challengeTargetScore!,
      echoRoundsCleared: _roundsCleared,
      echoShieldsRemaining: _shields.clamp(0, 3),
    );

    if (!mounted) return;
    final shareText = outcome.completedTriadNow
        ? DailySchedule.formatTriadShareText(
            dayNumber: ctrl.todayDayNumber,
            streak: outcome.streak,
            totalScore: ctrl.todayTriadState.totalTriadScore,
            sprintScore:
                ctrl.todayTriadState.stageScores[GameId.opsSprint.storageKey],
            stage2Game: ctrl.todayTriadStage2Game,
            stage2Score: ctrl
                .todayTriadState.stageScores[ctrl.todayTriadStage2Game.storageKey],
            mathGridScore:
                ctrl.todayTriadState.stageScores[GameId.mathGrid.storageKey],
          )
        : DailySchedule.formatGameShareText(
            gameId: GameId.echoGrid,
            difficulty: widget.difficulty,
            score: score,
            stars: stars,
            detailLine: '$_roundsCleared/${_rounds.length} rounds · ${_shields.clamp(0, 3)} shields left',
            dayNumber: widget.isDaily ? ctrl.todayDayNumber : null,
            challengeCode: challengeCode,
          );

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameResultDialog(
        controller: ctrl,
        gameId: GameId.echoGrid,
        difficulty: widget.difficulty,
        puzzleId: _puzzleId,
        score: score,
        stars: stars,
        xpEarned: outcome.xpEarned,
        leveledUp: outcome.leveledUp,
        newLevel: outcome.newLevel,
        newRankTitle: outcome.newRankTitle,
        unlockedMilestones: outcome.unlockedMilestones,
        shareText: shareText,
        challengeCode: challengeCode,
        challengerTargetScore: widget.challengeTargetScore,
        isDaily: widget.isDaily,
        dayNumber: widget.isDaily ? ctrl.todayDayNumber : null,
        streak: outcome.streak,
        completedTriadNow: outcome.completedTriadNow,
        clockRollbackBlocked: outcome.clockRollbackBlocked,
        statChips: [
          ('Score', '$score'),
          ('Rounds', '$_roundsCleared/${_rounds.length}'),
          ('Shields', '${_shields.clamp(0, 3)}/3'),
        ],
        onContinueTriad: widget.partOfTriad ? widget.onContinueTriad : null,
        onPlayAgain: widget.isDaily
            ? null
            : () {
                setState(() {
                  _startRun(seed: ctrl.nextPracticeSeed());
                });
              },
      ),
    );

    if (mounted && (!widget.partOfTriad || outcome.completedTriadNow)) {
      await ctrl.maybeShowInterstitialAfterCompletion();
    }
  }

  @override
  void dispose() {
    _studyTimer?.cancel();
    _clockTimer?.cancel();
    if (!_finished && _roundIndex > 0) {
      unawaited(
        widget.controller.analytics.logPuzzleAbandon(
          gameId: GameId.echoGrid.storageKey,
          puzzleId: _puzzleId,
          timeSpentSeconds: _elapsedSeconds,
          cellsFilled: _roundIndex,
        ),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (memInk, memFill) = colors.pillarPalette(SkillPillar.memory);
    final round = _rounds[_roundIndex];
    final showTargets = _studying || _peeking;
    final isAdFree = widget.controller.progress.isAdFree;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isDaily
              ? 'Daily Echo Grid'
              : 'Echo Grid · ${widget.difficulty.label}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'How to Play',
            onPressed: () => showHowToPlaySheet(context, GameId.echoGrid),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: memFill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Round ${round.roundNumber}/${_rounds.length}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: memInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Icon(
                          i < _shields
                              ? Icons.shield_rounded
                              : Icons.shield_outlined,
                          size: 20,
                          color: i < _shields ? memInk : colors.border,
                        ),
                    ],
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed:
                        showTargets || _hintLoading || _finished
                            ? null
                            : _onQuickPeek,
                    icon: Icon(
                      isAdFree ? Icons.visibility_outlined : Icons.ondemand_video,
                      size: 18,
                    ),
                    label: Text(isAdFree ? 'Quick Peek' : 'Peek (Ad)'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: showTargets ? memFill : colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: showTargets ? memInk : colors.border,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      showTargets
                          ? 'MEMORIZE · ${round.kind.label}'
                          : 'RECALL · ${round.kind.instruction}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: showTargets ? memInk : colors.primaryInk,
                      ),
                    ),
                    if (!showTargets) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${_foundTargets.length}/${round.targets.length} found',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.secondaryInk,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final maxDim = constraints.biggest.shortestSide
                          .clamp(120.0, 340.0);
                      final n = round.gridSize;
                      const gap = 8.0;
                      final tileSize =
                          ((maxDim - gap * (n - 1)) / n).floorToDouble();

                      return FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var r = 0; r < n; r++) ...[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var c = 0; c < n; c++) ...[
                                    _buildTile(
                                      colors,
                                      memInk,
                                      memFill,
                                      round,
                                      r,
                                      c,
                                      tileSize,
                                      showTargets,
                                    ),
                                    if (c < n - 1) const SizedBox(width: gap),
                                  ],
                                ],
                              ),
                              if (r < n - 1) const SizedBox(height: gap),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile(
    AppColors colors,
    Color memInk,
    Color memFill,
    EchoGridRound round,
    int r,
    int c,
    double size,
    bool showTargets,
  ) {
    final coord = (r, c);
    final targetIdx = round.targets.indexOf(coord);
    final isTarget = targetIdx != -1;
    final isFound = _foundTargets.contains(coord);
    final isWrong = _wrongFlashCell == coord;
    final lit = isFound || (showTargets && isTarget);

    Color fill = colors.surface;
    Color border = colors.border;
    if (isWrong) {
      fill = colors.errorFill;
      border = colors.errorInk;
    } else if (lit) {
      fill = isFound ? colors.accentSoft : memFill;
      border = isFound ? colors.accent : memInk;
    }

    final showOrderNumber = round.kind == EchoRoundKind.ordered && lit && isTarget;

    return Semantics(
      key: ValueKey('echo_tile_${round.gridSize}_${r}_$c'),
      button: !showTargets && !isFound,
      label: 'Tile row ${r + 1} column ${c + 1}',
      child: InkWell(
        onTap: showTargets || isFound ? null : () => _onTileTap(r, c),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          key: ValueKey('echo_anim_${round.gridSize}_${r}_$c'),
          duration: const Duration(milliseconds: 140),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: border,
              width: lit || isWrong ? 2.4 : 1.2,
            ),
          ),
          child: Center(
            child: showOrderNumber
                ? Text(
                    '${targetIdx + 1}',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: (size * 0.4).clamp(16.0, 26.0),
                      fontWeight: FontWeight.w800,
                      color: isFound ? colors.accent : memInk,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  )
                : (lit
                    ? Icon(
                        isFound ? Icons.check_rounded : Icons.circle,
                        color: isFound ? colors.accent : memInk,
                        size: (size * 0.36).clamp(14.0, 24.0),
                      )
                    : null),
          ),
        ),
      ),
    );
  }
}
