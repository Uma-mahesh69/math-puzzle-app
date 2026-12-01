import 'dart:convert';
import 'dart:math';

import 'package:mathgrid_engine/mathgrid_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/player_progress.dart';

abstract class StorageService {
  Future<PlayerProgress> loadProgress();
  Future<void> saveProgress(PlayerProgress progress);
}

class SharedPrefsStorageService implements StorageService {
  static const _v2Key = 'mindforge_player_progress_v2';
  static const _legacyV1Key = 'mathgrid_player_progress_v1';

  @override
  Future<PlayerProgress> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_v2Key) ?? prefs.getString(_legacyV1Key);
    if (raw == null || raw.isEmpty) {
      return PlayerProgress.initial();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PlayerProgress.fromJson(decoded);
      }
    } catch (_) {
      // Corrupt state falls back safely rather than crashing startup.
    }
    return PlayerProgress.initial();
  }

  @override
  Future<void> saveProgress(PlayerProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_v2Key, jsonEncode(progress.toJson()));
  }
}

/// Pure, deterministic streak and clock-rollback guard rules.
class StreakRules {
  const StreakRules._();

  /// Returns `true` when the device clock appears earlier than a previously
  /// observed UTC calendar date.
  static bool isClockRolledBack(PlayerProgress progress, String todayUtcKey) {
    final maxSeen = progress.maxUtcDateSeen;
    if (maxSeen == null) return false;
    return todayUtcKey.compareTo(maxSeen) < 0;
  }

  /// Synchronizes [maxUtcDateSeen] and resets [currentStreak] to 0 if at least
  /// one full UTC day was missed (ignoring clock-rollback states).
  static PlayerProgress syncDate(PlayerProgress progress, String todayUtcKey) {
    if (isClockRolledBack(progress, todayUtcKey)) {
      return progress;
    }

    final yesterdayKey = DailySchedule.previousUtcDateKey(todayUtcKey);
    final lastCompleted = progress.lastDailyCompletedUtcDate;
    final streakAlive = lastCompleted == null ||
        lastCompleted == todayUtcKey ||
        lastCompleted == yesterdayKey;

    final currentTriad = progress.dailyTriadState;
    final freshTriad =
        (currentTriad != null && currentTriad.dateKey == todayUtcKey)
            ? currentTriad
            : DailyTriadState(
                dateKey: todayUtcKey,
                stageScores: const {},
                triadBonusAwarded: false,
              );

    return progress.copyWith(
      maxUtcDateSeen: todayUtcKey,
      currentStreak: streakAlive ? progress.currentStreak : 0,
      dailyTriadState: freshTriad,
    );
  }

  /// Computes the active visible streak for [todayUtcKey].
  static int effectiveStreak(PlayerProgress progress, String todayUtcKey) {
    final last = progress.lastDailyCompletedUtcDate;
    if (last == null) return 0;
    if (isClockRolledBack(progress, todayUtcKey)) {
      return progress.currentStreak;
    }
    final yesterday = DailySchedule.previousUtcDateKey(todayUtcKey);
    if (last == todayUtcKey || last == yesterday) {
      return progress.currentStreak;
    }
    return 0;
  }

  /// Applies a daily completion on [todayUtcKey], protecting against
  /// duplicate scoring or clock-rollback streak inflation.
  static PlayerProgress recordDailyCompletion({
    required PlayerProgress progress,
    required String todayUtcKey,
    required int score,
    bool incrementAdCounter = true,
  }) {
    if (progress.completedDailyDates.contains(todayUtcKey)) {
      return progress;
    }

    if (isClockRolledBack(progress, todayUtcKey)) {
      // Do not inflate streaks or overwrite maxUtcDateSeen on backward clock.
      return progress;
    }

    final yesterdayKey = DailySchedule.previousUtcDateKey(todayUtcKey);
    final newStreak = progress.lastDailyCompletedUtcDate == yesterdayKey
        ? progress.currentStreak + 1
        : 1;
    final newBest = max(progress.bestStreak, newStreak);
    final updatedCompleted = {...progress.completedDailyDates, todayUtcKey};

    return progress.copyWith(
      currentStreak: newStreak,
      bestStreak: newBest,
      lastDailyCompletedUtcDate: todayUtcKey,
      maxUtcDateSeen: todayUtcKey,
      completedDailyDates: updatedCompleted,
      totalScore: progress.totalScore + score,
      completedPuzzlesSinceAd: progress.isAdFree
          ? 0
          : (incrementAdCounter
              ? progress.completedPuzzlesSinceAd + 1
              : progress.completedPuzzlesSinceAd),
    );
  }
}
