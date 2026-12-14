import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/custom_slot.dart';

enum HapticLevel { off, light, medium, strong }

/// App preferences: theme, haptic strength, and the six custom buttons.
/// Everything is stored as one JSON string so export/import is the same format.
class SettingsService extends ChangeNotifier {
  static final SettingsService _i = SettingsService._();
  factory SettingsService() => _i;
  SettingsService._();

  static const _key = 'config_v2';

  ThemeMode _theme = ThemeMode.system;
  HapticLevel _haptic = HapticLevel.medium;
  List<CustomSlot> _slots = List.of(CustomSlot.defaults);
  SharedPreferences? _prefs;

  ThemeMode get themeMode => _theme;
  HapticLevel get haptic => _haptic;
  List<CustomSlot> get customSlots => List.unmodifiable(_slots);

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      final raw = _prefs!.getString(_key);
      if (raw != null) _apply(raw);
    } catch (e) {
      debugPrint('settings load failed: $e');
    }
  }

  Future<void> setThemeMode(ThemeMode m) async {
    _theme = m;
    _changed();
  }

  Future<void> setHaptic(HapticLevel l) async {
    _haptic = l;
    _changed();
  }

  Future<void> updateSlot(int index, {String? title, int? cmd, String? icon}) async {
    final i = _slots.indexWhere((s) => s.index == index);
    if (i < 0) return;
    final t = title?.trim();
    _slots[i] = _slots[i].copyWith(
      title: (t == null || t.isEmpty) ? null : t,
      irCommand: (cmd != null && cmd >= 0 && cmd <= 0xFF) ? cmd : null,
      iconKey: (icon != null && CustomSlot.icons.containsKey(icon)) ? icon : null,
    );
    _changed();
  }

  Future<void> resetSlot(int index) async {
    final i = _slots.indexWhere((s) => s.index == index);
    if (i < 0) return;
    _slots[i] = CustomSlot.defaults[index - 1];
    _changed();
  }

  Future<void> resetAll() async {
    _theme = ThemeMode.system;
    _haptic = HapticLevel.medium;
    _slots = List.of(CustomSlot.defaults);
    _changed();
  }

  String exportJson() => const JsonEncoder.withIndent('  ').convert(_toMap());

  /// Returns false (and changes nothing) if the text is not a valid backup.
  bool importJson(String text) {
    try {
      final before = exportJson();
      final ok = _apply(text);
      if (!ok) {
        _apply(before);
        return false;
      }
      _changed();
      return true;
    } catch (_) {
      return false;
    }
  }

  Map<String, Object> _toMap() => {
        'version': 2,
        'theme': _theme.name,
        'haptic': _haptic.name,
        'slots': _slots.map((s) => s.toJson()).toList(),
      };

  bool _apply(String raw) {
    final data = jsonDecode(raw);
    if (data is! Map) return false;

    final t = data['theme'];
    _theme = ThemeMode.values.firstWhere(
      (m) => m.name == t,
      orElse: () => ThemeMode.system,
    );
    final h = data['haptic'];
    _haptic = HapticLevel.values.firstWhere(
      (m) => m.name == h,
      orElse: () => HapticLevel.medium,
    );

    final next = List.of(CustomSlot.defaults);
    final slots = data['slots'];
    if (slots is List) {
      for (final s in slots) {
        if (s is! Map) continue;
        final idx = s['index'];
        if (idx is! int || idx < 1 || idx > next.length) continue;
        final title = s['title'];
        final cmd = s['cmd'];
        final icon = s['icon'];
        next[idx - 1] = next[idx - 1].copyWith(
          title: (title is String && title.trim().isNotEmpty && title.length <= 24)
              ? title.trim()
              : null,
          irCommand: (cmd is int && cmd >= 0 && cmd <= 0xFF) ? cmd : null,
          iconKey: (icon is String && CustomSlot.icons.containsKey(icon)) ? icon : null,
        );
      }
    } else if (data['theme'] == null && data['haptic'] == null) {
      return false; // nothing recognisable
    }
    _slots = next;
    return true;
  }

  void _changed() {
    notifyListeners();
    _prefs?.setString(_key, exportJson());
  }
}
