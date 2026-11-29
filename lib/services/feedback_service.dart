import 'package:flutter/services.dart';

class FeedbackService {
  const FeedbackService();

  Future<void> tap({required bool sound, required bool haptics}) async {
    if (haptics) {
      try {
        await HapticFeedback.selectionClick();
      } catch (_) {}
    }
    if (sound) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  Future<void> error({required bool sound, required bool haptics}) async {
    if (haptics) {
      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}
    }
    if (sound) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {}
    }
  }

  Future<void> success({required bool sound, required bool haptics}) async {
    if (haptics) {
      try {
        await HapticFeedback.heavyImpact();
      } catch (_) {}
    }
    if (sound) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }
}
