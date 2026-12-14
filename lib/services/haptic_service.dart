import 'package:flutter/services.dart';
import 'settings_service.dart';

/// Haptic feedback scaled by the user's chosen strength.
class HapticService {
  HapticService._();

  static HapticLevel get _l => SettingsService().haptic;

  static void _play(Future<void> Function() light, Future<void> Function() medium,
      Future<void> Function() strong) {
    try {
      switch (_l) {
        case HapticLevel.off:
          return;
        case HapticLevel.light:
          light();
        case HapticLevel.medium:
          medium();
        case HapticLevel.strong:
          strong();
      }
    } catch (_) {}
  }

  static void triggerButtonFeedback() =>
      _play(HapticFeedback.selectionClick, HapticFeedback.lightImpact, HapticFeedback.mediumImpact);

  static void triggerDpadFeedback() => triggerButtonFeedback();

  static void triggerOkFeedback() =>
      _play(HapticFeedback.lightImpact, HapticFeedback.mediumImpact, HapticFeedback.heavyImpact);

  static void triggerPowerFeedback() =>
      _play(HapticFeedback.mediumImpact, HapticFeedback.heavyImpact, HapticFeedback.heavyImpact);

  /// Used by the settings screen right after the level changes.
  static void preview() => triggerOkFeedback();
}
