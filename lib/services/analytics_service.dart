import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

abstract class AnalyticsService {
  Future<void> initialize({required bool enableFirebase});

  Future<void> logAppOpen({required bool isFirstOpen});

  Future<void> logPuzzleStart({
    required String puzzleType,
    required String difficulty,
    required String puzzleId,
  });

  Future<void> logPuzzleComplete({
    required String puzzleId,
    required int solveTimeSeconds,
    required int hintsUsed,
    required String difficulty,
  });

  Future<void> logPuzzleAbandon({
    required String puzzleId,
    required int timeSpentSeconds,
    required int cellsFilled,
  });

  Future<void> logHintRequested({
    required String puzzleId,
    required int hintNumber,
  });

  Future<void> logRewardedAdShown({
    required String puzzleId,
    required bool loadedSuccess,
  });

  Future<void> logInterstitialShown({required int afterPuzzleCount});

  Future<void> logShareTapped({
    required String puzzleId,
    required String shareMethod,
  });

  Future<void> logPurchaseStarted({required String productId});

  Future<void> logPurchaseCompleted({
    required String productId,
    required String price,
  });

  Future<void> logPurchaseRestored({required String productId});

  Future<void> logConsentShown();

  Future<void> logConsentGranted({required String consentMode});

  Future<void> recordError(Object error, StackTrace stack);
}

class FirebaseAnalyticsService implements AnalyticsService {
  FirebaseAnalytics? _analytics;
  FirebaseCrashlytics? _crashlytics;
  bool _enabled = false;

  @override
  Future<void> initialize({required bool enableFirebase}) async {
    if (!enableFirebase) {
      _enabled = false;
      return;
    }
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _analytics = FirebaseAnalytics.instance;
      _crashlytics = FirebaseCrashlytics.instance;

      FlutterError.onError = _crashlytics!.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        unawaited(_crashlytics!.recordError(error, stack, fatal: true));
        return true;
      };
      _enabled = true;
    } catch (e) {
      // Gracefully fall back if google-services.json is absent in local builds.
      debugPrint('Firebase unavailable, continuing in local mode: $e');
      _enabled = false;
    }
  }

  Future<void> _log(String name, [Map<String, Object>? params]) async {
    if (!_enabled || _analytics == null) return;
    try {
      await _analytics!.logEvent(name: name, parameters: params);
    } catch (_) {
      // Never allow analytics failure to interrupt gameplay.
    }
  }

  @override
  Future<void> logAppOpen({required bool isFirstOpen}) => _log('app_open', {
        'timestamp': DateTime.now().toUtc().toIso8601String(),
        'is_first_open': isFirstOpen ? 1 : 0,
      });

  @override
  Future<void> logPuzzleStart({
    required String puzzleType,
    required String difficulty,
    required String puzzleId,
  }) =>
      _log('puzzle_start', {
        'puzzle_type': puzzleType,
        'difficulty': difficulty,
        'puzzle_id': puzzleId,
      });

  @override
  Future<void> logPuzzleComplete({
    required String puzzleId,
    required int solveTimeSeconds,
    required int hintsUsed,
    required String difficulty,
  }) =>
      _log('puzzle_complete', {
        'puzzle_id': puzzleId,
        'solve_time_seconds': solveTimeSeconds,
        'hints_used': hintsUsed,
        'difficulty': difficulty,
      });

  @override
  Future<void> logPuzzleAbandon({
    required String puzzleId,
    required int timeSpentSeconds,
    required int cellsFilled,
  }) =>
      _log('puzzle_abandon', {
        'puzzle_id': puzzleId,
        'time_spent': timeSpentSeconds,
        'cells_filled': cellsFilled,
      });

  @override
  Future<void> logHintRequested({
    required String puzzleId,
    required int hintNumber,
  }) =>
      _log('hint_requested', {
        'puzzle_id': puzzleId,
        'hint_number': hintNumber,
      });

  @override
  Future<void> logRewardedAdShown({
    required String puzzleId,
    required bool loadedSuccess,
  }) =>
      _log('rewarded_ad_shown', {
        'puzzle_id': puzzleId,
        'ad_loaded_success': loadedSuccess ? 1 : 0,
      });

  @override
  Future<void> logInterstitialShown({required int afterPuzzleCount}) =>
      _log('interstitial_shown', {'after_puzzle_count': afterPuzzleCount});

  @override
  Future<void> logShareTapped({
    required String puzzleId,
    required String shareMethod,
  }) =>
      _log('share_tapped', {
        'puzzle_id': puzzleId,
        'share_method': shareMethod,
      });

  @override
  Future<void> logPurchaseStarted({required String productId}) =>
      _log('purchase_started', {'product_id': productId});

  @override
  Future<void> logPurchaseCompleted({
    required String productId,
    required String price,
  }) =>
      _log('purchase_completed', {'product_id': productId, 'price': price});

  @override
  Future<void> logPurchaseRestored({required String productId}) =>
      _log('purchase_restored', {'product_id': productId});

  @override
  Future<void> logConsentShown() => _log('consent_shown');

  @override
  Future<void> logConsentGranted({required String consentMode}) =>
      _log('consent_granted', {'personalised_or_non': consentMode});

  @override
  Future<void> recordError(Object error, StackTrace stack) async {
    if (_enabled && _crashlytics != null) {
      await _crashlytics!.recordError(error, stack);
    }
  }
}
