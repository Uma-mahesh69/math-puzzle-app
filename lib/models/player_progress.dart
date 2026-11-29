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

  int get totalPracticeSolved =>
      practiceSolvedByDifficulty.values.fold(0, (a, b) => a + b);

  int practiceSolvedFor(Difficulty d) => practiceSolvedByDifficulty[d.name] ?? 0;

  int? bestScoreFor(Difficulty d) => bestScoreByDifficulty[d.name];

  int? bestTimeFor(Difficulty d) => bestTimeByDifficulty[d.name];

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
      completedDailyDates: {
        for (final d in json['completedDailyDates'] as List<dynamic>? ?? const [])
          if (d is String) d,
      },
      totalScore: json['totalScore'] as int? ?? 0,
      practiceSolvedByDifficulty: readIntMap('practiceSolvedByDifficulty'),
      bestScoreByDifficulty: readIntMap('bestScoreByDifficulty'),
      bestTimeByDifficulty: readIntMap('bestTimeByDifficulty'),
      completedPuzzlesSinceAd: json['completedPuzzlesSinceAd'] as int? ?? 0,
      activeDailySession:
          rawSession == null ? null : DailyPuzzleSession.fromJson(rawSession),
    );
  }
}
