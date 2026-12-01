import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

import '../controllers/game_controller.dart';
import '../models/player_progress.dart';
import '../theme/app_theme.dart';
import '../widgets/game_result_dialog.dart';
import '../widgets/how_to_play_sheet.dart';
import '../widgets/number_pad.dart';
import '../widgets/puzzle_grid.dart';

enum PuzzleLaunchMode {
  daily,
  yesterdayReadOnly,
  practice,
}

class PuzzleScreen extends StatefulWidget {
  const PuzzleScreen({
    super.key,
    required this.controller,
    required this.mode,
    this.practiceDifficulty,
    this.practiceSeed,
    this.partOfTriad = false,
    this.challengeTargetScore,
    this.onContinueTriad,
  });

  final GameController controller;
  final PuzzleLaunchMode mode;
  final Difficulty? practiceDifficulty;
  final int? practiceSeed;
  final bool partOfTriad;
  final int? challengeTargetScore;
  final VoidCallback? onContinueTriad;

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  late MathGridPuzzle _puzzle;
  late List<List<int?>> _playerGrid;
  late Set<(int, int)> _hintedCells;
  Set<(int, int)> _errorCells = {};
  (int, int)? _selectedCell;

  int _elapsedSeconds = 0;
  int _mistakes = 0;
  bool _completed = false;
  int? _finalScore;
  bool _hintLoading = false;
  Timer? _timer;
  final List<({List<List<int?>> grid, (int, int)? selected})> _undoStack = [];

  bool get _isDaily => widget.mode == PuzzleLaunchMode.daily;
  bool get _isYesterday => widget.mode == PuzzleLaunchMode.yesterdayReadOnly;
  bool get _isReadOnly => _completed || _isYesterday;

  @override
  void initState() {
    super.initState();
    _loadPuzzle(initial: true);
  }

  void _loadPuzzle({bool initial = false}) {
    _timer?.cancel();
    _undoStack.clear();
    final ctrl = widget.controller;

    if (_isYesterday) {
      _puzzle = ctrl.getYesterdayDailyPuzzle();
      _playerGrid = [
        for (final row in _puzzle.solution) [for (final v in row) v],
      ];
      _hintedCells = {};
      _errorCells = {};
      _selectedCell = null;
      _elapsedSeconds = 0;
      _mistakes = 0;
      _completed = true;
      _finalScore = null;
      return;
    }

    if (_isDaily) {
      _puzzle = ctrl.getTodayDailyPuzzle();
      final session = ctrl.loadOrCreateTodayDailySession(_puzzle);
      _playerGrid = [
        for (final row in session.gridValues) List<int?>.from(row),
      ];
      _hintedCells = Set<(int, int)>.from(session.hintedCells);
      _elapsedSeconds = session.elapsedSeconds;
      _mistakes = session.mistakes;
      _completed = session.completed || ctrl.isTodayDailyCompleted;
      _finalScore = session.score;
      _errorCells = {};
    } else {
      final d = widget.practiceDifficulty ?? Difficulty.easy;
      _puzzle = ctrl.createPracticePuzzle(
        d,
        seed: initial ? widget.practiceSeed : null,
      );
      _playerGrid = _puzzle.createEmptyPlayerGrid();
      _hintedCells = {};
      _elapsedSeconds = 0;
      _mistakes = 0;
      _completed = false;
      _finalScore = null;
      _errorCells = {};
    }

    _selectedCell = _findFirstEditableCell();

    if (!_completed) {
      unawaited(
        ctrl.analytics.logPuzzleStart(
          gameId: GameId.mathGrid.storageKey,
          puzzleType: _isDaily ? 'daily' : 'practice',
          difficulty: _puzzle.difficulty.name,
          puzzleId: _puzzle.id,
        ),
      );
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || _completed) return;
        setState(() {
          _elapsedSeconds++;
        });
        if (_isDaily && _elapsedSeconds % 5 == 0) {
          unawaited(_persistDailySession());
        }
      });
    } else if (initial && _isDaily && _finalScore != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showCompletionModal(clockRollbackBlocked: false);
      });
    }
  }

  (int, int)? _findFirstEditableCell() {
    for (var r = 0; r < _puzzle.size; r++) {
      for (var c = 0; c < _puzzle.size; c++) {
        if (!_puzzle.isGiven(r, c) && !_hintedCells.contains((r, c))) {
          if (_playerGrid[r][c] == null) return (r, c);
        }
      }
    }
    for (var r = 0; r < _puzzle.size; r++) {
      for (var c = 0; c < _puzzle.size; c++) {
        if (!_puzzle.isGiven(r, c) && !_hintedCells.contains((r, c))) {
          return (r, c);
        }
      }
    }
    return null;
  }

  Future<void> _persistDailySession() async {
    if (!_isDaily || _completed) return;
    await widget.controller.saveDailySession(
      DailyPuzzleSession(
        dateKey: widget.controller.todayUtcKey,
        gridValues: _playerGrid,
        hintedCells: _hintedCells,
        elapsedSeconds: _elapsedSeconds,
        mistakes: _mistakes,
        completed: false,
      ),
    );
  }

  void _onCellTap(int r, int c) {
    if (_isReadOnly) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    if (_puzzle.isGiven(r, c) || _hintedCells.contains((r, c))) return;
    final p = widget.controller.progress;
    unawaited(
      widget.controller.feedback.tap(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );
    setState(() {
      _selectedCell = (r, c);
    });
  }

  List<List<int?>> _cloneGrid(List<List<int?>> source) => [
        for (final row in source) List<int?>.from(row),
      ];

  void _onDigit(int digit) {
    if (_isReadOnly) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final sel = _selectedCell ?? _findFirstEditableCell();
    if (sel == null) return;
    final (r, c) = sel;
    if (_puzzle.isGiven(r, c) || _hintedCells.contains((r, c))) return;

    final p = widget.controller.progress;
    unawaited(
      widget.controller.feedback.tap(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );

    final changed = _playerGrid[r][c] != digit;
    setState(() {
      if (changed) {
        _undoStack.add((grid: _cloneGrid(_playerGrid), selected: (r, c)));
        _playerGrid[r][c] = digit;
        _errorCells.remove((r, c));
      }
      _selectedCell = _nextEmptyAfter(r, c) ?? (r, c);
    });

    if (_isDaily && changed) {
      unawaited(_persistDailySession());
    }
  }

  (int, int)? _nextEmptyAfter(int startR, int startC) {
    final n = _puzzle.size;
    final startIdx = startR * n + startC;
    for (var offset = 1; offset <= n * n; offset++) {
      final idx = (startIdx + offset) % (n * n);
      final r = idx ~/ n;
      final c = idx % n;
      if (!_puzzle.isGiven(r, c) &&
          !_hintedCells.contains((r, c)) &&
          _playerGrid[r][c] == null) {
        return (r, c);
      }
    }
    return null;
  }

  void _onBackspace() {
    if (_isReadOnly) return;
    final sel = _selectedCell;
    if (sel == null) return;
    final (r, c) = sel;
    if (_puzzle.isGiven(r, c) || _hintedCells.contains((r, c))) return;
    if (_playerGrid[r][c] == null && !_errorCells.contains((r, c))) return;

    final p = widget.controller.progress;
    unawaited(
      widget.controller.feedback.tap(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );

    final hadValue = _playerGrid[r][c] != null;
    setState(() {
      if (hadValue) {
        _undoStack.add((grid: _cloneGrid(_playerGrid), selected: (r, c)));
      }
      _playerGrid[r][c] = null;
      _errorCells.remove((r, c));
    });
    if (_isDaily && hadValue) {
      unawaited(_persistDailySession());
    }
  }

  void _onUndo() {
    if (_isReadOnly || _undoStack.isEmpty) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    final p = widget.controller.progress;
    unawaited(
      widget.controller.feedback.tap(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );

    final snap = _undoStack.removeLast();
    setState(() {
      for (var r = 0; r < _puzzle.size; r++) {
        for (var c = 0; c < _puzzle.size; c++) {
          if (!_puzzle.isGiven(r, c) && !_hintedCells.contains((r, c))) {
            _playerGrid[r][c] = snap.grid[r][c];
          }
        }
      }
      _errorCells = {};
      _selectedCell = snap.selected ?? _findFirstEditableCell();
    });
    if (_isDaily) {
      unawaited(_persistDailySession());
    }
  }

  void _onClearBoard() {
    if (_isReadOnly) return;
    var hasAnyValue = false;
    for (var r = 0; r < _puzzle.size && !hasAnyValue; r++) {
      for (var c = 0; c < _puzzle.size; c++) {
        if (!_puzzle.isGiven(r, c) &&
            !_hintedCells.contains((r, c)) &&
            _playerGrid[r][c] != null) {
          hasAnyValue = true;
          break;
        }
      }
    }
    if (!hasAnyValue && _errorCells.isEmpty) return;

    final p = widget.controller.progress;
    unawaited(
      widget.controller.feedback.tap(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );

    setState(() {
      if (hasAnyValue) {
        _undoStack.add(
          (grid: _cloneGrid(_playerGrid), selected: _selectedCell),
        );
      }
      for (var r = 0; r < _puzzle.size; r++) {
        for (var c = 0; c < _puzzle.size; c++) {
          if (!_puzzle.isGiven(r, c) && !_hintedCells.contains((r, c))) {
            _playerGrid[r][c] = null;
          }
        }
      }
      _errorCells = {};
      _selectedCell = _findFirstEditableCell();
    });
    if (_isDaily) {
      unawaited(_persistDailySession());
    }
  }

  Future<void> _onHint() async {
    if (_isReadOnly || _hintLoading) return;

    (int, int)? targetCell;
    // Prefer an empty cell, or an incorrect cell if all are filled.
    for (var r = 0; r < _puzzle.size && targetCell == null; r++) {
      for (var c = 0; c < _puzzle.size; c++) {
        if (!_puzzle.isGiven(r, c) &&
            !_hintedCells.contains((r, c)) &&
            _playerGrid[r][c] == null) {
          targetCell = (r, c);
          break;
        }
      }
    }
    if (targetCell == null) {
      final wrong = _puzzle.findIncorrectCells(_playerGrid);
      if (wrong.isNotEmpty) {
        targetCell = wrong.first;
      }
    }
    if (targetCell == null) return;

    setState(() => _hintLoading = true);
    final granted = await widget.controller.requestHint(
      puzzleId: _puzzle.id,
      hintNumber: _hintedCells.length + 1,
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
              'Hint unavailable offline or ad not ready. Unlock unlimited hints in Settings.',
            ),
          ),
        );
      return;
    }

    final (r, c) = targetCell;
    setState(() {
      _playerGrid[r][c] = _puzzle.solution[r][c];
      _hintedCells.add((r, c));
      _errorCells.remove((r, c));
      _selectedCell = _findFirstEditableCell();
    });
    if (_isDaily) {
      unawaited(_persistDailySession());
    }
    if (_puzzle.isCompleteAndValid(_playerGrid)) {
      await _handleSolved();
    }
  }

  Future<void> _onCheck() async {
    if (_isReadOnly) return;

    var hasEmpty = false;
    for (var r = 0; r < _puzzle.size; r++) {
      for (var c = 0; c < _puzzle.size; c++) {
        if (_playerGrid[r][c] == null) {
          hasEmpty = true;
          break;
        }
      }
    }

    if (hasEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
            content: Text('Fill all blank tiles before checking your solution.'),
          ),
        );
      return;
    }

    final errors = _puzzle.findIncorrectCells(_playerGrid);
    if (errors.isEmpty && _puzzle.isCompleteAndValid(_playerGrid)) {
      await _handleSolved();
      return;
    }

    final p = widget.controller.progress;
    unawaited(
      widget.controller.feedback.error(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );
    setState(() {
      _mistakes++;
      _errorCells = errors.toSet();
    });
    if (_isDaily) {
      unawaited(_persistDailySession());
    }
  }

  Future<void> _handleSolved() async {
    _timer?.cancel();
    final ctrl = widget.controller;
    final p = ctrl.progress;
    unawaited(
      ctrl.feedback.success(
        sound: p.soundEnabled,
        haptics: p.hapticsEnabled,
      ),
    );

    final score = DailySchedule.calculateScore(
      difficulty: _puzzle.difficulty,
      elapsedSeconds: _elapsedSeconds,
      hintsUsed: _hintedCells.length,
      mistakes: _mistakes,
    );
    final wonChallenge = widget.challengeTargetScore != null &&
        score > widget.challengeTargetScore!;

    var clockRollback = false;
    if (_isDaily) {
      final dailyOutcome = await ctrl.completeDailyPuzzle(
        puzzle: _puzzle,
        hintedCells: _hintedCells,
        elapsedSeconds: _elapsedSeconds,
        mistakes: _mistakes,
        partOfTriad: widget.partOfTriad,
        isChallenge: widget.challengeTargetScore != null,
        wonChallenge: wonChallenge,
      );
      clockRollback = dailyOutcome.clockRollbackBlocked;
    } else {
      await ctrl.completePracticePuzzle(
        puzzle: _puzzle,
        hintedCells: _hintedCells,
        elapsedSeconds: _elapsedSeconds,
        mistakes: _mistakes,
        isChallenge: widget.challengeTargetScore != null,
        wonChallenge: wonChallenge,
      );
    }

    if (!mounted) return;
    setState(() {
      _completed = true;
      _finalScore = score;
      _errorCells = {};
    });

    await _showCompletionModal(
      clockRollbackBlocked: clockRollback,
      outcome: ctrl.lastRunOutcome,
    );
    if (mounted && (!widget.partOfTriad || ctrl.isTodayTriadComplete)) {
      await ctrl.maybeShowInterstitialAfterCompletion();
    }
  }

  Future<void> _showCompletionModal({
    required bool clockRollbackBlocked,
    GameRunOutcome? outcome,
  }) {
    final ctrl = widget.controller;
    final score = _finalScore ?? _puzzle.difficulty.baseScore;
    final par = _puzzle.difficulty.parSeconds;
    final stars = (_hintedCells.isEmpty && _mistakes <= 1 && _elapsedSeconds <= par)
        ? 3
        : (_hintedCells.length <= 1 ? 2 : 1);
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');

    final completedTriadNow =
        widget.partOfTriad && ctrl.isTodayTriadComplete && _isDaily;
    final challengeCode = ChallengeCodec.encode(
      gameId: GameId.mathGrid,
      difficulty: _puzzle.difficulty,
      seed: _puzzle.seed,
      challengerScore: score,
    );

    final shareText = completedTriadNow
        ? DailySchedule.formatTriadShareText(
            dayNumber: ctrl.todayDayNumber,
            streak: ctrl.effectiveStreak,
            totalScore: ctrl.todayTriadState.totalTriadScore,
            sprintScore:
                ctrl.todayTriadState.stageScores[GameId.opsSprint.storageKey],
            stage2Game: ctrl.todayTriadStage2Game,
            stage2Score: ctrl
                .todayTriadState.stageScores[ctrl.todayTriadStage2Game.storageKey],
            mathGridScore:
                ctrl.todayTriadState.stageScores[GameId.mathGrid.storageKey],
          )
        : DailySchedule.formatShareText(
            puzzle: _puzzle,
            hintedCells: _hintedCells,
            elapsedSeconds: _elapsedSeconds,
            score: score,
            dayNumber: _isDaily ? ctrl.todayDayNumber : null,
            streak: _isDaily ? ctrl.effectiveStreak : null,
          );

    final lvl = ctrl.progress.levelInfo;
    final xpEst = ProgressionRules.computeXpAward(
      difficulty: _puzzle.difficulty,
      stars: stars,
      isDaily: _isDaily,
      isTriadCompletion: completedTriadNow,
      wonChallenge: widget.challengeTargetScore != null &&
          score > widget.challengeTargetScore!,
    );

    return showDialog<void>(
      context: context,
      builder: (_) => GameResultDialog(
        controller: ctrl,
        gameId: GameId.mathGrid,
        difficulty: _puzzle.difficulty,
        puzzleId: _puzzle.id,
        score: score,
        stars: stars,
        xpEarned: outcome?.xpEarned ?? xpEst,
        leveledUp: outcome?.leveledUp ?? false,
        newLevel: outcome?.newLevel ?? lvl.level,
        newRankTitle: outcome?.newRankTitle ?? lvl.rankTitle,
        unlockedMilestones: outcome?.unlockedMilestones ?? const [],
        shareText: shareText,
        challengeCode: challengeCode,
        challengerTargetScore: widget.challengeTargetScore,
        isDaily: _isDaily,
        dayNumber: _isDaily ? ctrl.todayDayNumber : null,
        streak: _isDaily ? ctrl.effectiveStreak : null,
        completedTriadNow: completedTriadNow,
        clockRollbackBlocked: clockRollbackBlocked,
        statChips: [
          ('Time', '$mins:$secs'),
          ('Score', '$score pts'),
          ('Hints', '${_hintedCells.length}'),
        ],
        onContinueTriad: widget.partOfTriad ? widget.onContinueTriad : null,
        onPlayAgain: _isDaily
            ? null
            : () {
                setState(() {
                  _loadPuzzle();
                });
              },
      ),
    );
  }

  int _countFilledPlayerCells() {
    var count = 0;
    for (var r = 0; r < _puzzle.size; r++) {
      for (var c = 0; c < _puzzle.size; c++) {
        if (!_puzzle.isGiven(r, c) && _playerGrid[r][c] != null) {
          count++;
        }
      }
    }
    return count;
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (!_completed && !_isYesterday) {
      final filled = _countFilledPlayerCells();
      if (filled > 0 || _elapsedSeconds >= 5) {
        unawaited(
          widget.controller.analytics.logPuzzleAbandon(
            gameId: GameId.mathGrid.storageKey,
            puzzleId: _puzzle.id,
            timeSpentSeconds: _elapsedSeconds,
            cellsFilled: filled,
          ),
        );
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final ctrl = widget.controller;
    final isAdFree = ctrl.progress.isAdFree;

    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');

    final titleText = _isYesterday
        ? 'Yesterday · ${_puzzle.difficulty.label}'
        : _isDaily
            ? 'Daily #${ctrl.todayDayNumber} · ${_puzzle.difficulty.label}'
            : 'Practice · ${_puzzle.difficulty.label}';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titleText,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'How to Play',
            onPressed: () => showHowToPlaySheet(context, GameId.mathGrid),
            icon: const Icon(Icons.help_outline),
          ),
          if (!_isReadOnly)
            IconButton(
              tooltip: 'Clear board',
              onPressed: _onClearBoard,
              icon: const Icon(Icons.restart_alt),
            ),
          if (!_isYesterday)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '$mins:$secs',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: colors.secondaryInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
          child: Column(
            children: [
              Text(
                _isYesterday
                    ? 'Yesterday’s puzzle (read-only · no streak credit)'
                    : 'Order of operations: × and ÷ before + and −',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: colors.secondaryInk),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: PuzzleGrid(
                      puzzle: _puzzle,
                      playerGrid: _playerGrid,
                      selectedCell: _selectedCell,
                      hintedCells: _hintedCells,
                      errorCells: _errorCells,
                      readOnly: _isReadOnly,
                      onCellTap: _onCellTap,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (_completed && _isDaily && _finalScore != null) ...[
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: () =>
                        _showCompletionModal(clockRollbackBlocked: false),
                    icon: const Icon(Icons.share),
                    label: const Text('View & Share Result'),
                  ),
                ),
              ] else if (!_isReadOnly) ...[
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: _undoStack.isEmpty ? null : _onUndo,
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Undo'),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: _hintLoading ? null : _onHint,
                          icon: Icon(
                            isAdFree
                                ? Icons.lightbulb_outline
                                : Icons.ondemand_video,
                            size: 18,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(_hintLoading
                                ? '...'
                                : (isAdFree ? 'Hint' : 'Hint (Ad)')),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          onPressed: _onCheck,
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Check'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                NumberPad(
                  enabled: !_isReadOnly,
                  onDigit: _onDigit,
                  onBackspace: _onBackspace,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
