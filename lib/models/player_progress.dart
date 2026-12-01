import 'dart:math';

import 'package:mathgrid_engine/mathgrid_engine.dart';

class DailyPuzzleSession {
  const DailyPuzzleSession({
    required this.dateKey,
    required this.gridValues,
    required this.hintedCells,
    required this.elapsedSeconds,
    required this.mistakes,
    required this.completed,
    this.score,
  });

  final String dateKey;
  final List<List<int?>> gridValues;
  final Set<(int, int)> hintedCells;
  final int elapsedSeconds;
  final int mistakes;
  final bool completed;
  final int? score;

  DailyPuzzleSession copyWith({
    String? dateKey,
    List<List<int?>>? gridValues,
    Set<(int, int)>? hintedCells,
    int? elapsedSeconds,
    int? mistakes,
    bool? completed,
    int? score,
  }) {
    return DailyPuzzleSession(
      dateKey: dateKey ?? this.dateKey,
      gridValues: gridValues ?? this.gridValues,
      hintedCells: hintedCells ?? this.hintedCells,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      mistakes: mistakes ?? this.mistakes,
      completed: completed ?? this.completed,
      score: score ?? this.score,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'gridValues': gridValues,
        'hintedCells': [
          for (final (r, c) in hintedCells) [r, c],
        ],
        'elapsedSeconds': elapsedSeconds,
        'mistakes': mistakes,
        'completed': completed,
        'score': score,
      };

  factory DailyPuzzleSession.fromJson(Map<String, dynamic> json) {
    final rawGrid = json['gridValues'] as List<dynamic>? ?? const [];
    final grid = [
      for (final row in rawGrid)
        [
          for (final cell in row as List<dynamic>) cell as int?,
        ],
    ];

    final rawHints = json['hintedCells'] as List<dynamic>? ?? const [];
    final hints = <(int, int)>{
      for (final item in rawHints)
        if (item is List && item.length == 2) (item[0] as int, item[1] as int),
    };

    return DailyPuzzleSession(
      dateKey: json['dateKey'] as String? ?? '',
      gridValues: grid,
      hintedCells: hints,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      mistakes: json['mistakes'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      score: json['score'] as int?,
    );
  }
}

class DailyTriadState {
  const DailyTriadState({
    required this.dateKey,
    required this.stageScores,
    required this.triadBonusAwarded,
  });

  final String dateKey;

  /// Maps `GameId.storageKey` -> best daily score achieved on [dateKey].
  final Map<String, int> stageScores;
  final bool triadBonusAwarded;

  int completedStagesCount(GameId stage2Game) {
    var count = 0;
    if (stageScores.containsKey(GameId.opsSprint.storageKey)) count++;
    if (stageScores.containsKey(stage2Game.storageKey)) count++;
    if (stageScores.containsKey(GameId.mathGrid.storageKey)) count++;
    return count;
  }

  bool isTriadComplete(GameId stage2Game) =>
      completedStagesCount(stage2Game) == 3;

  int get totalTriadScore =>
      stageScores.values.fold(0, (sum, value) => sum + value);

  DailyTriadState copyWith({
    String? dateKey,
    Map<String, int>? stageScores,
    bool? triadBonusAwarded,
  }) {
    return DailyTriadState(
      dateKey: dateKey ?? this.dateKey,
      stageScores: stageScores ?? this.stageScores,
      triadBonusAwarded: triadBonusAwarded ?? this.triadBonusAwarded,
    );
  }

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'stageScores': stageScores,
        'triadBonusAwarded': triadBonusAwarded,
      };

  factory DailyTriadState.fromJson(Map<String, dynamic> json) {
    final rawScores = json['stageScores'] as Map<String, dynamic>? ?? const {};
    return DailyTriadState(
      dateKey: json['dateKey'] as String? ?? '',
      stageScores: {
        for (final e in rawScores.entries)
          if (e.value is num) e.key: (e.value as num).toInt(),
      },
      triadBonusAwarded: json['triadBonusAwarded'] as bool? ?? false,
    );
  }
}

class RunHistoryEntry {
  const RunHistoryEntry({
    required this.gameId,
    required this.difficulty,
    required this.score,
    required this.stars,
    required this.elapsedSeconds,
    required this.isDaily,
    required this.utcDateKey,
  });

  final GameId gameId;
  final Difficulty difficulty;
  final int score;
  final int stars;
  final int elapsedSeconds;
  final bool isDaily;
  final String utcDateKey;

  Map<String, dynamic> toJson() => {
        'gameId': gameId.storageKey,
        'difficulty': difficulty.name,
        'score': score,
        'stars': stars,
        'elapsedSeconds': elapsedSeconds,
        'isDaily': isDaily,
        'utcDateKey': utcDateKey,
      };

  factory RunHistoryEntry.fromJson(Map<String, dynamic> json) {
    final game =
        GameId.fromStorageKey(json['gameId'] as String? ?? '') ?? GameId.mathGrid;
    final diffName = json['difficulty'] as String? ?? 'easy';
    final diff = Difficulty.values.firstWhere(
      (d) => d.name == diffName,
      orElse: () => Difficulty.easy,
    );
    return RunHistoryEntry(
      gameId: game,
      difficulty: diff,
      score: (json['score'] as num?)?.toInt() ?? 0,
      stars: (json['stars'] as num?)?.toInt() ?? 1,
      elapsedSeconds: (json['elapsedSeconds'] as num?)?.toInt() ?? 0,
      isDaily: json['isDaily'] as bool? ?? false,
      utcDateKey: json['utcDateKey'] as String? ?? '',
    );
  }
}

class MilestoneCatalog {
  const MilestoneCatalog._();

  static const List<({String id, String title, String description})> all = [
    (
      id: 'first_spark',
      title: 'First Spark',
      description: 'Complete your very first MindForge run.',
    ),
    (
      id: 'all_rounder',
      title: 'All-Rounder',
      description: 'Play all 4 distinct game modes.',
    ),
    (
      id: 'triad_finisher',
      title: 'Triad Finisher',
      description: 'Complete all 3 stages of a Daily Triad workout.',
    ),
    (
      id: 'streak_3',
      title: 'Three-Day Habit',
      description: 'Reach a 3-day Daily streak.',
    ),
    (
      id: 'streak_7',
      title: 'Weekly Club',
      description: 'Reach a 7-day Daily streak.',
    ),
    (
      id: 'pure_deduction',
      title: 'Pure Deduction',
      description: 'Solve a MathGrid with zero hints and zero mistakes.',
    ),
    (
      id: 'hard_grid_master',
      title: 'Hard Grid Master',
      description: 'Solve a Hard 5×5 MathGrid.',
    ),
    (
      id: 'combo_runner',
      title: 'Combo Runner',
      description: 'Hit a 12+ answer streak in Ops Sprint.',
    ),
    (
      id: 'precision_sprinter',
      title: 'Precision Sprinter',
      description: 'Finish Ops Sprint with 90%+ accuracy (8+ solved).',
    ),
    (
      id: 'rule_decoder',
      title: 'Rule Decoder',
      description: 'Score 5/5 first-try answers in Sequence Lab.',
    ),
    (
      id: 'echo_savant',
      title: 'Echo Savant',
      description: 'Clear all 5 Echo Grid rounds without losing a shield.',
    ),
    (
      id: 'friendly_rival',
      title: 'Friendly Rival',
      description: 'Complete an offline Friend Challenge code.',
    ),
  ];
}

class PlayerProgress {
  const PlayerProgress({
    required this.onboardingCompleted,
    required this.soundEnabled,
    required this.hapticsEnabled,
    required this.themeModeIndex,
    required this.isAdFree,
    required this.currentStreak,
    required this.bestStreak,
    required this.lastDailyCompletedUtcDate,
    required this.maxUtcDateSeen,
    required this.completedDailyDates,
    required this.totalScore,
    required this.practiceSolvedByDifficulty,
    required this.bestScoreByDifficulty,
    required this.bestTimeByDifficulty,
    required this.completedPuzzlesSinceAd,
    this.activeDailySession,
    this.xp = 0,
    this.skillRatings = const {
      'logic': 0,
      'speed': 0,
      'patterns': 0,
      'memory': 0,
    },
    this.unlockedMilestones = const {},
    this.gamesPlayedByKey = const {},
    this.bestScoreByGameKey = const {},
    this.bestTimeByGameKey = const {},
    this.activeUtcDates = const {},
    this.recentRuns = const [],
    this.dailyTriadState,
    this.completedTriadDates = const {},
    this.challengesCompleted = 0,
  });

  factory PlayerProgress.initial() => const PlayerProgress(
        onboardingCompleted: false,
        soundEnabled: true,
        hapticsEnabled: true,
        themeModeIndex: 0,
        isAdFree: false,
        currentStreak: 0,
        bestStreak: 0,
        lastDailyCompletedUtcDate: null,
        maxUtcDateSeen: null,
        completedDailyDates: {},
        totalScore: 0,
        practiceSolvedByDifficulty: {},
        bestScoreByDifficulty: {},
        bestTimeByDifficulty: {},
        completedPuzzlesSinceAd: 0,
        activeDailySession: null,
        xp: 0,
        skillRatings: {'logic': 0, 'speed': 0, 'patterns': 0, 'memory': 0},
        unlockedMilestones: {},
        gamesPlayedByKey: {},
        bestScoreByGameKey: {},
        bestTimeByGameKey: {},
        activeUtcDates: {},
        recentRuns: [],
        dailyTriadState: null,
        completedTriadDates: {},
        challengesCompleted: 0,
      );

  final bool onboardingCompleted;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final int themeModeIndex; // 0: system, 1: light, 2: dark
  final bool isAdFree;
  final int currentStreak;
  final int bestStreak;
  final String? lastDailyCompletedUtcDate;
  final String? maxUtcDateSeen;
  final Set<String> completedDailyDates;
  final int totalScore;
  final Map<String, int> practiceSolvedByDifficulty;
  final Map<String, int> bestScoreByDifficulty;
  final Map<String, int> bestTimeByDifficulty;
  final int completedPuzzlesSinceAd;
  final DailyPuzzleSession? activeDailySession;

  // v2 Platform Progression
  final int xp;
  final Map<String, int> skillRatings;
  final Set<String> unlockedMilestones;
  final Map<String, int> gamesPlayedByKey;
  final Map<String, int> bestScoreByGameKey;
  final Map<String, int> bestTimeByGameKey;
  final Set<String> activeUtcDates;
  final List<RunHistoryEntry> recentRuns;
  final DailyTriadState? dailyTriadState;
  final Set<String> completedTriadDates;
  final int challengesCompleted;

  int get totalPracticeSolved =>
      practiceSolvedByDifficulty.values.fold(0, (a, b) => a + b);

  int practiceSolvedFor(Difficulty d) => practiceSolvedByDifficulty[d.name] ?? 0;

  int? bestScoreFor(Difficulty d) => bestScoreByDifficulty[d.name];

  int? bestTimeFor(Difficulty d) => bestTimeByDifficulty[d.name];

  static String gameKey(GameId game, Difficulty d) => '${game.storageKey}:${d.name}';

  int totalPlayedForGame(GameId game) {
    var sum = 0;
    for (final d in Difficulty.values) {
      sum += gamesPlayedByKey[gameKey(game, d)] ?? 0;
    }
    if (game == GameId.mathGrid && sum == 0) {
      return totalPracticeSolved + completedDailyDates.length;
    }
    return sum;
  }

  int? bestScoreForGame(GameId game) {
    int? best;
    for (final d in Difficulty.values) {
      final v = bestScoreByGameKey[gameKey(game, d)];
      if (v != null && (best == null || v > best)) {
        best = v;
      }
    }
    if (game == GameId.mathGrid && best == null) {
      for (final d in Difficulty.values) {
        final v = bestScoreByDifficulty[d.name];
        if (v != null && (best == null || v > best)) {
          best = v;
        }
      }
    }
    return best;
  }

  int? bestScoreForGameDifficulty(GameId game, Difficulty d) =>
      bestScoreByGameKey[gameKey(game, d)] ??
      (game == GameId.mathGrid ? bestScoreByDifficulty[d.name] : null);

  int get totalRunsCompleted =>
      gamesPlayedByKey.values.fold(0, (a, b) => a + b);

  int skillFor(SkillPillar pillar) => skillRatings[pillar.key] ?? 0;

  ({int level, int currentIntoLevel, int nextLevelRequirement, String rankTitle})
      get levelInfo {
    var remaining = xp;
    var lvl = 1;
    while (remaining >= lvl * 100) {
      remaining -= lvl * 100;
      lvl++;
    }
    final title = switch (lvl) {
      <= 2 => 'Explorer',
      <= 5 => 'Tactician',
      <= 9 => 'Analyst',
      <= 14 => 'Strategist',
      _ => 'Grandmaster',
    };
    return (
      level: lvl,
      currentIntoLevel: remaining,
      nextLevelRequirement: lvl * 100,
      rankTitle: title,
    );
  }

  Set<GameId> get distinctGamesPlayed {
    final seen = <GameId>{};
    for (final key in gamesPlayedByKey.keys) {
      final prefix = key.split(':').first;
      final g = GameId.fromStorageKey(prefix);
      if (g != null && (gamesPlayedByKey[key] ?? 0) > 0) {
        seen.add(g);
      }
    }
    if (totalPracticeSolved > 0 || completedDailyDates.isNotEmpty) {
      seen.add(GameId.mathGrid);
    }
    return seen;
  }

  PlayerProgress copyWith({
    bool? onboardingCompleted,
    bool? soundEnabled,
    bool? hapticsEnabled,
    int? themeModeIndex,
    bool? isAdFree,
    int? currentStreak,
    int? bestStreak,
    String? lastDailyCompletedUtcDate,
    String? maxUtcDateSeen,
    Set<String>? completedDailyDates,
    int? totalScore,
    Map<String, int>? practiceSolvedByDifficulty,
    Map<String, int>? bestScoreByDifficulty,
    Map<String, int>? bestTimeByDifficulty,
    int? completedPuzzlesSinceAd,
    DailyPuzzleSession? activeDailySession,
    bool clearActiveDailySession = false,
    int? xp,
    Map<String, int>? skillRatings,
    Set<String>? unlockedMilestones,
    Map<String, int>? gamesPlayedByKey,
    Map<String, int>? bestScoreByGameKey,
    Map<String, int>? bestTimeByGameKey,
    Set<String>? activeUtcDates,
    List<RunHistoryEntry>? recentRuns,
    DailyTriadState? dailyTriadState,
    Set<String>? completedTriadDates,
    int? challengesCompleted,
  }) {
    return PlayerProgress(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      isAdFree: isAdFree ?? this.isAdFree,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastDailyCompletedUtcDate:
          lastDailyCompletedUtcDate ?? this.lastDailyCompletedUtcDate,
      maxUtcDateSeen: maxUtcDateSeen ?? this.maxUtcDateSeen,
      completedDailyDates: completedDailyDates ?? this.completedDailyDates,
      totalScore: totalScore ?? this.totalScore,
      practiceSolvedByDifficulty:
          practiceSolvedByDifficulty ?? this.practiceSolvedByDifficulty,
      bestScoreByDifficulty:
          bestScoreByDifficulty ?? this.bestScoreByDifficulty,
      bestTimeByDifficulty: bestTimeByDifficulty ?? this.bestTimeByDifficulty,
      completedPuzzlesSinceAd:
          completedPuzzlesSinceAd ?? this.completedPuzzlesSinceAd,
      activeDailySession: clearActiveDailySession
          ? null
          : (activeDailySession ?? this.activeDailySession),
      xp: xp ?? this.xp,
      skillRatings: skillRatings ?? this.skillRatings,
      unlockedMilestones: unlockedMilestones ?? this.unlockedMilestones,
      gamesPlayedByKey: gamesPlayedByKey ?? this.gamesPlayedByKey,
      bestScoreByGameKey: bestScoreByGameKey ?? this.bestScoreByGameKey,
      bestTimeByGameKey: bestTimeByGameKey ?? this.bestTimeByGameKey,
      activeUtcDates: activeUtcDates ?? this.activeUtcDates,
      recentRuns: recentRuns ?? this.recentRuns,
      dailyTriadState: dailyTriadState ?? this.dailyTriadState,
      completedTriadDates: completedTriadDates ?? this.completedTriadDates,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'onboardingCompleted': onboardingCompleted,
        'soundEnabled': soundEnabled,
        'hapticsEnabled': hapticsEnabled,
        'themeModeIndex': themeModeIndex,
        'isAdFree': isAdFree,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'lastDailyCompletedUtcDate': lastDailyCompletedUtcDate,
        'maxUtcDateSeen': maxUtcDateSeen,
        'completedDailyDates': completedDailyDates.toList(),
        'totalScore': totalScore,
        'practiceSolvedByDifficulty': practiceSolvedByDifficulty,
        'bestScoreByDifficulty': bestScoreByDifficulty,
        'bestTimeByDifficulty': bestTimeByDifficulty,
        'completedPuzzlesSinceAd': completedPuzzlesSinceAd,
        'activeDailySession': activeDailySession?.toJson(),
        'xp': xp,
        'skillRatings': skillRatings,
        'unlockedMilestones': unlockedMilestones.toList(),
        'gamesPlayedByKey': gamesPlayedByKey,
        'bestScoreByGameKey': bestScoreByGameKey,
        'bestTimeByGameKey': bestTimeByGameKey,
        'activeUtcDates': activeUtcDates.toList(),
        'recentRuns': [for (final r in recentRuns) r.toJson()],
        'dailyTriadState': dailyTriadState?.toJson(),
        'completedTriadDates': completedTriadDates.toList(),
        'challengesCompleted': challengesCompleted,
      };

  factory PlayerProgress.fromJson(Map<String, dynamic> json) {
    Map<String, int> readIntMap(String key) {
      final raw = json[key] as Map<String, dynamic>?;
      if (raw == null) return const {};
      return {
        for (final e in raw.entries)
          if (e.value is num) e.key: (e.value as num).toInt(),
      };
    }

    final rawSession = json['activeDailySession'] as Map<String, dynamic>?;
    final rawTriad = json['dailyTriadState'] as Map<String, dynamic>?;
    final rawRuns = json['recentRuns'] as List<dynamic>? ?? const [];

    final practiceMap = readIntMap('practiceSolvedByDifficulty');
    final bestScoreMap = readIntMap('bestScoreByDifficulty');
    final bestTimeMap = readIntMap('bestTimeByDifficulty');
    final gamesPlayedMap = readIntMap('gamesPlayedByKey');
    final bestGameScoreMap = readIntMap('bestScoreByGameKey');
    final bestGameTimeMap = readIntMap('bestTimeByGameKey');

    // Legacy v1->v2 backfill if gamesPlayedByKey wasn't populated yet.
    final migratedPlayed = Map<String, int>.from(gamesPlayedMap);
    final migratedBestScore = Map<String, int>.from(bestGameScoreMap);
    final migratedBestTime = Map<String, int>.from(bestGameTimeMap);
    if (migratedPlayed.isEmpty && practiceMap.isNotEmpty) {
      for (final d in Difficulty.values) {
        final count = practiceMap[d.name] ?? 0;
        if (count > 0) {
          migratedPlayed[gameKey(GameId.mathGrid, d)] = count;
        }
        final bs = bestScoreMap[d.name];
        if (bs != null) {
          migratedBestScore[gameKey(GameId.mathGrid, d)] = bs;
        }
        final bt = bestTimeMap[d.name];
        if (bt != null) {
          migratedBestTime[gameKey(GameId.mathGrid, d)] = bt;
        }
      }
    }

    final completedDates = {
      for (final d in json['completedDailyDates'] as List<dynamic>? ?? const [])
        if (d is String) d,
    };

    final rawSkills = readIntMap('skillRatings');
    final skills = {
      'logic': rawSkills['logic'] ?? (completedDates.isNotEmpty || practiceMap.isNotEmpty ? 35 : 0),
      'speed': rawSkills['speed'] ?? 0,
      'patterns': rawSkills['patterns'] ?? 0,
      'memory': rawSkills['memory'] ?? 0,
    };

    final loadedXp = (json['xp'] as num?)?.toInt() ??
        ((completedDates.length +
                practiceMap.values.fold<int>(0, (a, b) => a + b)) *
            45);

    return PlayerProgress(
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      themeModeIndex: json['themeModeIndex'] as int? ?? 0,
      isAdFree: json['isAdFree'] as bool? ?? false,
      currentStreak: json['currentStreak'] as int? ?? 0,
      bestStreak: json['bestStreak'] as int? ?? 0,
      lastDailyCompletedUtcDate: json['lastDailyCompletedUtcDate'] as String?,
      maxUtcDateSeen: json['maxUtcDateSeen'] as String?,
      completedDailyDates: completedDates,
      totalScore: json['totalScore'] as int? ?? 0,
      practiceSolvedByDifficulty: practiceMap,
      bestScoreByDifficulty: bestScoreMap,
      bestTimeByDifficulty: bestTimeMap,
      completedPuzzlesSinceAd: json['completedPuzzlesSinceAd'] as int? ?? 0,
      activeDailySession:
          rawSession == null ? null : DailyPuzzleSession.fromJson(rawSession),
      xp: loadedXp,
      skillRatings: skills,
      unlockedMilestones: {
        for (final m in json['unlockedMilestones'] as List<dynamic>? ?? const [])
          if (m is String) m,
      },
      gamesPlayedByKey: migratedPlayed,
      bestScoreByGameKey: migratedBestScore,
      bestTimeByGameKey: migratedBestTime,
      activeUtcDates: {
        for (final d in json['activeUtcDates'] as List<dynamic>? ?? completedDates)
          if (d is String) d,
      },
      recentRuns: [
        for (final r in rawRuns)
          if (r is Map<String, dynamic>) RunHistoryEntry.fromJson(r),
      ],
      dailyTriadState:
          rawTriad == null ? null : DailyTriadState.fromJson(rawTriad),
      completedTriadDates: {
        for (final d in json['completedTriadDates'] as List<dynamic>? ?? const [])
          if (d is String) d,
      },
      challengesCompleted: (json['challengesCompleted'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Pure progression helper computing upward-friendly skill updates, XP rewards,
/// and newly unlocked milestones.
class ProgressionRules {
  const ProgressionRules._();

  static int computeSkillTarget({
    required Difficulty difficulty,
    required int stars,
    required int hintsUsed,
  }) {
    final diffBase = switch (difficulty) {
      Difficulty.easy => 52,
      Difficulty.medium => 72,
      Difficulty.hard => 90,
    };
    final starAdj = switch (stars) {
      >= 3 => 10,
      2 => 0,
      _ => -10,
    };
    final hintPenalty = min(15, hintsUsed * 5);
    return (diffBase + starAdj - hintPenalty).clamp(35, 100);
  }

  static int updateSkillRating(int current, int performanceTarget) {
    if (current == 0) return performanceTarget;
    if (performanceTarget >= current) {
      // Smooth upward gain without punishing exploration.
      return ((current * 0.65) + (performanceTarget * 0.35)).round().clamp(1, 100);
    }
    // Gentle floor: never drop sharply from trying a harder tier or relaxing.
    return max(current - 1, ((current * 0.92) + (performanceTarget * 0.08)).round());
  }

  static int computeXpAward({
    required Difficulty difficulty,
    required int stars,
    required bool isDaily,
    required bool isTriadCompletion,
    required bool wonChallenge,
  }) {
    final base = switch (difficulty) {
      Difficulty.easy => 35,
      Difficulty.medium => 55,
      Difficulty.hard => 80,
    };
    final starBonus = (stars - 1) * 15;
    final dailyBonus = isDaily ? 20 : 0;
    final triadBonus = isTriadCompletion ? 150 : 0;
    final challengeBonus = wonChallenge ? 50 : 0;
    return base + starBonus + dailyBonus + triadBonus + challengeBonus;
  }
}
