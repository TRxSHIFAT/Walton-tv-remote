import 'package:flutter/material.dart';

/// Motion language used across the whole app.
class Motion {
  static const Duration press = Duration(milliseconds: 110);
  static const Duration release = Duration(milliseconds: 360);
  static const Duration page = Duration(milliseconds: 420);
  static const Duration entrance = Duration(milliseconds: 520);
  static const Duration holdDelay = Duration(milliseconds: 350);
  static const Duration holdRepeat = Duration(milliseconds: 110);
  static const Curve spring = Curves.easeOutBack;
  static const Curve smooth = Curves.easeOutCubic;
}

/// Premium soft-lit surface (gradient + hairline highlight + layered shadows).
BoxDecoration surfaceDecoration({
  required bool isDark,
  bool pressed = false,
  double radius = 20,
  bool circle = false,
  Color? glow,
  bool selected = false,
}) {
  final List<Color> grad = isDark
      ? (pressed
          ? const [Color(0xFF171A21), Color(0xFF1D2029)]
          : const [Color(0xFF262A36), Color(0xFF1B1E27)])
      : (pressed
          ? const [Color(0xFFE9EEF5), Color(0xFFF4F7FB)]
          : const [Color(0xFFFFFFFF), Color(0xFFEDF1F7)]);

  final shadows = pressed
      ? <BoxShadow>[
          BoxShadow(
            color: isDark ? Colors.black54 : const Color(0x33A8B4C8),
            offset: const Offset(1, 1),
            blurRadius: 3,
          ),
          if (glow != null)
            BoxShadow(color: glow.withAlpha(110), blurRadius: 18, spreadRadius: 1),
        ]
      : <BoxShadow>[
          BoxShadow(
            color: isDark ? const Color(0xCC050608) : const Color(0x80B9C5D8),
            offset: const Offset(4, 6),
            blurRadius: 12,
          ),
          BoxShadow(
            color: isDark ? const Color(0x14FFFFFF) : const Color(0xE6FFFFFF),
            offset: const Offset(-3, -3),
            blurRadius: 8,
          ),
        ];

  return BoxDecoration(
    shape: circle ? BoxShape.circle : BoxShape.rectangle,
    borderRadius: circle ? null : BorderRadius.circular(radius),
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: grad,
    ),
    border: Border.all(
      color: selected
          ? (glow ?? Colors.blueAccent).withAlpha(160)
          : (isDark ? const Color(0x1AFFFFFF) : const Color(0xB3FFFFFF)),
      width: 1,
    ),
    boxShadow: shadows,
  );
}

/// Fade + gentle rise route for secondary screens (Settings).
Route<T> premiumRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: Motion.page,
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Motion.smooth);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}
