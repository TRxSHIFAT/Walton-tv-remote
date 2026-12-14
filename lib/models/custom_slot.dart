import 'package:flutter/material.dart';
import 'remote_command.dart';

/// A user-editable button (name, IR code, icon). Six exist: 1-2 on the main
/// page, 3-6 on the "More Controls" page.
@immutable
class CustomSlot {
  final int index; // 1..6
  final String defaultTitle;
  final int defaultCmd;
  final String defaultIcon;
  final Color accentColor;
  final String title;
  final int irCommand;
  final String iconKey;

  const CustomSlot({
    required this.index,
    required this.defaultTitle,
    required this.defaultCmd,
    required this.defaultIcon,
    required this.accentColor,
    required this.title,
    required this.irCommand,
    required this.iconKey,
  });

  const CustomSlot._default(
    this.index,
    String title,
    int cmd,
    String icon,
    this.accentColor,
  )   : defaultTitle = title,
        defaultCmd = cmd,
        defaultIcon = icon,
        title = title,
        irCommand = cmd,
        iconKey = icon;

  static const Map<String, IconData> icons = {
    'tv': Icons.live_tv_rounded,
    'youtube': Icons.play_arrow_rounded,
    'video': Icons.smart_display_rounded,
    'settings': Icons.settings_rounded,
    'send': Icons.near_me_rounded,
    'movie': Icons.movie_rounded,
    'play': Icons.play_circle_filled_rounded,
    'folder': Icons.folder_open_rounded,
    'star': Icons.star_rounded,
    'grid': Icons.grid_view_rounded,
    'home': Icons.home_rounded,
    'music': Icons.music_note_rounded,
    'remote': Icons.settings_remote_rounded,
    'apps': Icons.apps_rounded,
    'cast': Icons.cast_rounded,
    'bolt': Icons.bolt_rounded,
  };

  IconData get icon => icons[iconKey] ?? Icons.tune_rounded;
  String get hex => hexByte(irCommand);
  String get frame => irFrameHex(irCommand);
  bool get isEdited =>
      title != defaultTitle || irCommand != defaultCmd || iconKey != defaultIcon;
  String get location => index <= 2 ? 'Main page' : 'More controls';

  CustomSlot copyWith({String? title, int? irCommand, String? iconKey}) {
    return CustomSlot(
      index: index,
      defaultTitle: defaultTitle,
      defaultCmd: defaultCmd,
      defaultIcon: defaultIcon,
      accentColor: accentColor,
      title: title ?? this.title,
      irCommand: irCommand ?? this.irCommand,
      iconKey: iconKey ?? this.iconKey,
    );
  }

  Map<String, Object> toJson() =>
      {'index': index, 'title': title, 'cmd': irCommand, 'icon': iconKey};

  static const List<CustomSlot> defaults = [
    CustomSlot._default(1, 'IP TV', 0x15, 'tv', Color(0xFF2979FF)),
    CustomSlot._default(2, 'YouTube VIP', 0x41, 'youtube', Color(0xFFFF0000)),
    CustomSlot._default(3, 'Video Player', 0x57, 'video', Color(0xFF1E88E5)),
    CustomSlot._default(4, 'Settings', 0x5A, 'settings', Color(0xFF455A64)),
    CustomSlot._default(5, 'LocalSend', 0x5C, 'send', Color(0xFF00B0FF)),
    CustomSlot._default(6, 'Movie', 0x5D, 'movie', Color(0xFFFF9800)),
  ];
}
