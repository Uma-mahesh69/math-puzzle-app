import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/game_result_dialog.dart';
import '../widgets/how_to_play_sheet.dart';

class SequenceLabScreen extends StatefulWidget {
  const SequenceLabScreen({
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
  State<SequenceLabScreen> createState() => _SequenceLabScreenState();
}

class _SequenceLabScreenState extends State<SequenceLabScreen> {
  late List<SequencePuzzle> _puzzles;
  late int _activeSeed;
  int _index = 0;
  int _firstTryCorrect = 0;
  int _hintsUsed = 0;
  int _elapsedSeconds = 0;
  bool _hintLoading = false;
  bool _clueVisible = false;
  int? _pickedOption;
  bool _finished = false;
  Timer? _timer;

  String get _puzzleId => widget.isDaily
      ? 'daily:sequence_lab:${widget.controller.todayUtcKey}'
      : 'practice:sequence_lab:$_activeSeed';

  @override
  void initState() {
    super.initState();
    _startRun(seed: widget.seed);
  }

  void _startRun({required int seed}) {
    _timer?.cancel();
    _activeSeed = seed;
    _puzzles = SequenceLabEngine.generateSet(
      difficulty: widget.difficulty,
      seed: _activeSeed,
      count: 5,
    );
    _index = 0;
    _firstTryCorrect = 0;
    _hintsUsed = 0;
    _elapsedSeconds = 0;
    _hintLoading = false;
    _clueVisible = false;
    _pickedOption = null;
    _finished = false;

    unawaited(
      widget.controller.analytics.logPuzzleStart(
        gameId: GameId.sequenceLab.storageKey,
        puzzleType: widget.isDaily ? 'daily' : 'practice',
        difficulty: widget.difficulty.name,
        puzzleId: _puzzleId,
      ),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _finished) return;
      setState(() => _elapsedSeconds++);
    });
  }

  void _onPickOption(int optionIdx) {
    if (_pickedOption != null || _finished) return;
    final current = _puzzles[_index];
    final isRight = optionIdx == current.correctIndex;
    final p = widget.controller.progress;

    unawaited(
      isRight
          ? widget.controller.feedback
              .tap(sound: p.soundEnabled, haptics: p.hapticsEnabled)
          : widget.controller.feedback
              .error(sound: p.soundEnabled, haptics: p.hapticsEnabled),
    );

    setState(() {
      _pickedOption = optionIdx;
      if (isRight) _firstTryCorrect++;
    });
  }

  Future<void> _onRuleClue() async {
    if (_clueVisible || _pickedOption != null || _hintLoading || _finished) {
      return;
    }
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
              'Rule clue unavailable offline or ad not ready. Unlock unlimited clues in Settings.',
            ),
          ),
        );
      return;
    }

    setState(() {
      _clueVisible = true;
      _hintsUsed++;
    });
  }

  Future<void> _onNext() async {
    if (_index + 1 < _puzzles.length) {
      setState(() {
        _index++;
        _pickedOption = null;
        _clueVisible = false;
      });
      return;
    }
    await _finishRun();
  }

  Future<void> _finishRun() async {
    if (_finished) return;
    _timer?.cancel();
    setState(() => _finished = true);

    final ctrl = widget.controller;
    final p = ctrl.progress;
    unawaited(
      ctrl.feedback.success(sound: p.soundEnabled, haptics: p.hapticsEnabled),
    );

    final score = SequenceLabEngine.calculateScore(
      difficulty: widget.difficulty,
      firstTryCorrect: _firstTryCorrect,
      totalPuzzles: _puzzles.length,
      hintsUsed: _hintsUsed,
      elapsedSeconds: _elapsedSeconds,
    );
    final stars = SequenceLabEngine.calculateStars(
      firstTryCorrect: _firstTryCorrect,
      totalPuzzles: _puzzles.length,
      hintsUsed: _hintsUsed,
    );
    final challengeCode = ChallengeCodec.encode(
      gameId: GameId.sequenceLab,
      difficulty: widget.difficulty,
      seed: _activeSeed,
      challengerScore: score,
    );

    final outcome = await ctrl.recordCompletedRun(
      gameId: GameId.sequenceLab,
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
      sequenceFirstTry: _firstTryCorrect,
      sequenceTotal: _puzzles.length,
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
            gameId: GameId.sequenceLab,
            difficulty: widget.difficulty,
            score: score,
            stars: stars,
            detailLine: '$_firstTryCorrect/${_puzzles.length} rules cracked · ${_elapsedSeconds}s',
            dayNumber: widget.isDaily ? ctrl.todayDayNumber : null,
            challengeCode: challengeCode,
          );

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameResultDialog(
        controller: ctrl,
        gameId: GameId.sequenceLab,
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
          ('Cracked', '$_firstTryCorrect/${_puzzles.length}'),
          ('Time', '${_elapsedSeconds}s'),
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
    _timer?.cancel();
    if (!_finished && _index > 0) {
      unawaited(
        widget.controller.analytics.logPuzzleAbandon(
          gameId: GameId.sequenceLab.storageKey,
          puzzleId: _puzzleId,
          timeSpentSeconds: _elapsedSeconds,
          cellsFilled: _index,
        ),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (patInk, patFill) = colors.pillarPalette(SkillPillar.patterns);
    final puzzle = _puzzles[_index];
    final answered = _pickedOption != null;
    final isAdFree = widget.controller.progress.isAdFree;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isDaily
              ? 'Daily Sequence Lab'
              : 'Sequence Lab · ${widget.difficulty.label}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'How to Play',
            onPressed: () => showHowToPlaySheet(context, GameId.sequenceLab),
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
                      color: patFill,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Puzzle ${_index + 1}/${_puzzles.length}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: patInk,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: answered || _clueVisible || _hintLoading
                        ? null
                        : _onRuleClue,
                    icon: Icon(
                      isAdFree
                          ? Icons.lightbulb_outline
                          : Icons.ondemand_video,
                      size: 18,
                    ),
                    label: Text(_clueVisible
                        ? 'Clue Shown'
                        : (isAdFree ? 'Rule Clue' : 'Clue (Ad)')),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              Text(
                                'Find the missing number in the pattern',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.secondaryInk,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  for (final term in puzzle.terms)
                                    Container(
                                      constraints: const BoxConstraints(
                                        minWidth: 46,
                                        minHeight: 46,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: term == null
                                            ? patFill
                                            : colors.givenTile,
                                        borderRadius: BorderRadius.circular(12),
                                        border: term == null
                                            ? Border.all(
                                                color: patInk,
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: Text(
                                        term == null
                                            ? (answered
                                                ? '${puzzle.answer}'
                                                : '?')
                                            : '$term',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: term == null
                                              ? patInk
                                              : colors.primaryInk,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_clueVisible && !answered) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.hintFill,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.lightbulb, color: colors.hintInk),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  puzzle.ruleClue,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: colors.hintInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (answered) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _pickedOption == puzzle.correctIndex
                                ? colors.accentSoft
                                : colors.errorFill,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _pickedOption == puzzle.correctIndex
                                    ? 'Pattern Cracked!'
                                    : 'Answer: ${puzzle.answer}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: _pickedOption == puzzle.correctIndex
                                      ? colors.accent
                                      : colors.errorInk,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                puzzle.ruleSummary,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.primaryInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!answered)
                _buildOptions(colors, patInk, patFill, puzzle)
              else
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _onNext,
                    child: Text(
                      _index + 1 < _puzzles.length
                          ? 'Next Puzzle'
                          : 'View Results',
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(
    AppColors colors,
    Color patInk,
    Color patFill,
    SequencePuzzle puzzle,
  ) {
    Widget btn(int i) {
      return Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.border, width: 1.2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _onPickOption(i),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            child: Text(
              '${puzzle.options[i]}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: btn(0)),
            const SizedBox(width: 10),
            Expanded(child: btn(1)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: btn(2)),
            const SizedBox(width: 10),
            Expanded(child: btn(3)),
          ],
        ),
      ],
    );
  }
}
