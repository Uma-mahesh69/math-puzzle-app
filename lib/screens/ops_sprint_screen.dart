import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/game_result_dialog.dart';
import '../widgets/how_to_play_sheet.dart';

class OpsSprintScreen extends StatefulWidget {
  const OpsSprintScreen({
    super.key,
    required this.controller,
    required this.difficulty,
    required this.seed,
    this.isDaily = false,
    this.partOfTriad = false,
    this.durationSeconds = 60,
    this.challengeTargetScore,
    this.onContinueTriad,
  });

  final GameController controller;
  final Difficulty difficulty;
  final int seed;
  final bool isDaily;
  final bool partOfTriad;
  final int durationSeconds;
  final int? challengeTargetScore;
  final VoidCallback? onContinueTriad;

  @override
  State<OpsSprintScreen> createState() => _OpsSprintScreenState();
}

class _OpsSprintScreenState extends State<OpsSprintScreen> {
  late List<OpsSprintPrompt> _deck;
  late int _activeSeed;
  int _promptIndex = 0;
  int _secondsLeft = 60;
  int _elapsedSeconds = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  int _combo = 0;
  int _bestCombo = 0;
  int _liveScore = 0;
  bool _boostUsed = false;
  bool _hintLoading = false;
  bool _paused = false;
  bool _finished = false;

  int? _tappedOptionIndex;
  bool? _tappedWasCorrect;
  final List<(String prompt, String answer)> _missed = [];
  Timer? _timer;

  String get _puzzleId => widget.isDaily
      ? 'daily:ops_sprint:${widget.controller.todayUtcKey}'
      : 'practice:ops_sprint:$_activeSeed';

  @override
  void initState() {
    super.initState();
    _startRun(seed: widget.seed);
  }

  void _startRun({required int seed}) {
    _timer?.cancel();
    _activeSeed = seed;
    _deck = OpsSprintEngine.generateDeck(
      difficulty: widget.difficulty,
      seed: _activeSeed,
      count: 65,
    );
    _promptIndex = 0;
    _secondsLeft = widget.durationSeconds;
    _elapsedSeconds = 0;
    _correctCount = 0;
    _wrongCount = 0;
    _combo = 0;
    _bestCombo = 0;
    _liveScore = 0;
    _boostUsed = false;
    _hintLoading = false;
    _paused = false;
    _finished = false;
    _tappedOptionIndex = null;
    _tappedWasCorrect = null;
    _missed.clear();

    unawaited(
      widget.controller.analytics.logPuzzleStart(
        gameId: GameId.opsSprint.storageKey,
        puzzleType: widget.isDaily ? 'daily' : 'practice',
        difficulty: widget.difficulty.name,
        puzzleId: _puzzleId,
      ),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _paused || _finished) return;
      setState(() {
        _elapsedSeconds++;
        _secondsLeft = max(0, _secondsLeft - 1);
      });
      if (_secondsLeft <= 0) {
        unawaited(_finishRun());
      }
    });
  }

  int get _multiplier => (_combo ~/ 4 + 1).clamp(1, 4);

  Future<void> _onOptionTap(int index) async {
    if (_finished || _tappedOptionIndex != null || _paused) return;
    final prompt = _deck[_promptIndex];
    final isCorrect = index == prompt.correctIndex;
    final p = widget.controller.progress;

    setState(() {
      _tappedOptionIndex = index;
      _tappedWasCorrect = isCorrect;
      if (isCorrect) {
        _correctCount++;
        _combo++;
        _bestCombo = max(_bestCombo, _combo);
        _liveScore += 20 * _multiplier;
      } else {
        _wrongCount++;
        _combo = 0;
        _liveScore = max(0, _liveScore - 5);
        _missed.add((prompt.promptText, prompt.correctAnswer));
      }
    });

    unawaited(
      isCorrect
          ? widget.controller.feedback
              .tap(sound: p.soundEnabled, haptics: p.hapticsEnabled)
          : widget.controller.feedback
              .error(sound: p.soundEnabled, haptics: p.hapticsEnabled),
    );

    await Future<void>.delayed(const Duration(milliseconds: 260));
    if (!mounted || _finished) return;

    if (_promptIndex + 1 >= _deck.length) {
      await _finishRun();
      return;
    }

    setState(() {
      _promptIndex++;
      _tappedOptionIndex = null;
      _tappedWasCorrect = null;
    });
  }

  Future<void> _onTimeBoost() async {
    if (_finished || _boostUsed || _hintLoading) return;
    setState(() {
      _hintLoading = true;
      _paused = true;
    });
    final granted = await widget.controller.requestHint(
      puzzleId: _puzzleId,
      hintNumber: 1,
    );
    if (!mounted) return;
    setState(() {
      _hintLoading = false;
      _paused = false;
    });
    if (!granted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
            content: Text(
              'Boost unavailable offline or ad not ready. Unlock unlimited boosts in Settings.',
            ),
          ),
        );
      return;
    }
    setState(() {
      _boostUsed = true;
      _secondsLeft += 10;
    });
  }

  Future<void> _finishRun() async {
    if (_finished) return;
    _timer?.cancel();
    setState(() {
      _finished = true;
    });

    final ctrl = widget.controller;
    final p = ctrl.progress;
    unawaited(
      ctrl.feedback.success(sound: p.soundEnabled, haptics: p.hapticsEnabled),
    );

    final totalAnswered = _correctCount + _wrongCount;
    final score = OpsSprintEngine.calculateScore(
      correctCount: _correctCount,
      wrongCount: _wrongCount,
      bestCombo: _bestCombo,
      totalAnswered: totalAnswered,
    );
    final stars = OpsSprintEngine.calculateStars(
      correctCount: _correctCount,
      totalAnswered: totalAnswered,
      difficulty: widget.difficulty,
    );
    final accuracy = totalAnswered > 0 ? (_correctCount / totalAnswered) : 0.0;
    final challengeCode = ChallengeCodec.encode(
      gameId: GameId.opsSprint,
      difficulty: widget.difficulty,
      seed: _activeSeed,
      challengerScore: score,
    );

    final outcome = await ctrl.recordCompletedRun(
      gameId: GameId.opsSprint,
      difficulty: widget.difficulty,
      puzzleId: _puzzleId,
      score: score,
      stars: stars,
      elapsedSeconds: _elapsedSeconds,
      hintsUsed: _boostUsed ? 1 : 0,
      isDaily: widget.isDaily,
      isTriadStage: widget.partOfTriad,
      isChallenge: widget.challengeTargetScore != null,
      wonChallenge: widget.challengeTargetScore != null &&
          score > widget.challengeTargetScore!,
      sprintBestCombo: _bestCombo,
      sprintAccuracy: accuracy,
    );

    if (!mounted) return;
    final accPct = (accuracy * 100).round();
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
            gameId: GameId.opsSprint,
            difficulty: widget.difficulty,
            score: score,
            stars: stars,
            detailLine: '$_correctCount solved · $accPct% acc · $_bestCombo× streak',
            dayNumber: widget.isDaily ? ctrl.todayDayNumber : null,
            challengeCode: challengeCode,
          );

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameResultDialog(
        controller: ctrl,
        gameId: GameId.opsSprint,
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
          ('Solved', '$_correctCount/$totalAnswered'),
          ('Accuracy', '$accPct%'),
          ('Best Streak', '$_bestCombo'),
        ],
        extraContent: _missed.isEmpty
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Review',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  for (final (q, a) in _missed.take(3))
                    Text(
                      '• $q  →  $a',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.of(context).secondaryInk,
                      ),
                    ),
                ],
              ),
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
    _timer?.cancel();
    if (!_finished && (_correctCount + _wrongCount) > 0) {
      unawaited(
        widget.controller.analytics.logPuzzleAbandon(
          gameId: GameId.opsSprint.storageKey,
          puzzleId: _puzzleId,
          timeSpentSeconds: _elapsedSeconds,
          cellsFilled: _correctCount + _wrongCount,
        ),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (speedInk, speedFill) = colors.pillarPalette(SkillPillar.speed);
    final prompt = _deck[_promptIndex];
    final ctrl = widget.controller;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isDaily
              ? 'Daily Ops Sprint'
              : 'Ops Sprint · ${widget.difficulty.label}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'How to Play',
            onPressed: () => showHowToPlaySheet(context, GameId.opsSprint),
            icon: const Icon(Icons.help_outline),
          ),
          if (!_finished)
            TextButton.icon(
              onPressed: _boostUsed || _hintLoading ? null : _onTimeBoost,
              icon: Icon(
                ctrl.progress.isAdFree
                    ? Icons.timer_outlined
                    : Icons.ondemand_video,
                size: 18,
              ),
              label: Text(_boostUsed ? 'Used' : '+10s'),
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
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _secondsLeft <= 10 ? colors.errorFill : speedFill,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_secondsLeft}s',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color:
                            _secondsLeft <= 10 ? colors.errorInk : speedInk,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (_secondsLeft / widget.durationSeconds)
                            .clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: colors.givenTile,
                        color: _secondsLeft <= 10 ? colors.errorInk : speedInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      '$_multiplier× · $_liveScore',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _kindLabel(prompt.kind),
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: colors.secondaryInk,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 32,
                            ),
                            child: Center(
                              child: Text(
                                prompt.promptText,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildOptionsGrid(colors, prompt),
            ],
          ),
        ),
      ),
    );
  }

  String _kindLabel(OpsPromptKind kind) {
    switch (kind) {
      case OpsPromptKind.evaluate:
        return 'SOLVE FAST';
      case OpsPromptKind.missingOperand:
        return 'FIND MISSING NUMBER';
      case OpsPromptKind.missingOperator:
        return 'PICK OPERATOR';
      case OpsPromptKind.compare:
        return 'COMPARE EXPRESSIONS';
    }
  }

  Widget _buildOptionsGrid(AppColors colors, OpsSprintPrompt prompt) {
    Widget optionButton(int index) {
      final isSelected = _tappedOptionIndex == index;
      final isCorrectOption = index == prompt.correctIndex;
      Color bg = colors.surface;
      Color border = colors.border;
      Color textInk = colors.primaryInk;

      if (_tappedOptionIndex != null) {
        if (isCorrectOption) {
          bg = colors.accentSoft;
          border = colors.accent;
          textInk = colors.accent;
        } else if (isSelected && _tappedWasCorrect == false) {
          bg = colors.errorFill;
          border = colors.errorInk;
          textInk = colors.errorInk;
        }
      }

      return Semantics(
        button: true,
        label: 'Option ${prompt.options[index]}',
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: border, width: isSelected ? 2.2 : 1.2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _finished ? null : () => _onOptionTap(index),
            child: Container(
              height: 60,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  prompt.options[index],
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: textInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (prompt.options.length == 3) {
      return Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            Expanded(child: optionButton(i)),
            if (i < 2) const SizedBox(width: 10),
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: optionButton(0)),
            const SizedBox(width: 10),
            Expanded(child: optionButton(1)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: optionButton(2)),
            const SizedBox(width: 10),
            Expanded(child: optionButton(3)),
          ],
        ),
      ],
    );
  }
}
