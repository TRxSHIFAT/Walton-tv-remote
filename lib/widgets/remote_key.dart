import 'package:flutter/material.dart';
import '../services/haptic_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import 'pressable_scale.dart';

/// The universal premium button: icon and/or label, circle or rounded rect.
class RemoteKey extends StatelessWidget {
  final VoidCallback onTap;
  final IconData? icon;
  final Widget? leading; // custom leading widget (e.g. brand badge)
  final String? label;
  final bool labelBelow; // circle buttons show label under the circle
  final double? width;
  final double? height;
  final double radius;
  final bool circle;
  final double iconSize;
  final double fontSize;
  final Color? accent;
  final bool horizontal; // leading + label in one row (wide buttons)
  final bool repeatOnHold;
  final bool power;

  const RemoteKey({
    super.key,
    required this.onTap,
    this.icon,
    this.leading,
    this.label,
    this.labelBelow = false,
    this.width,
    this.height,
    this.radius = 22,
    this.circle = false,
    this.iconSize = 24,
    this.fontSize = 13,
    this.accent,
    this.horizontal = false,
    this.repeatOnHold = false,
    this.power = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = RemoteColors.textPrimary(isDark);

    final button = PressableScale(
      onTap: onTap,
      repeatOnHold: repeatOnHold,
      pressedScale: power ? 0.92 : 0.95,
      onHaptic: power
          ? HapticService.triggerPowerFeedback
          : HapticService.triggerButtonFeedback,
      builder: (context, pressed) {
        final inner = _content(fg);
        if (power) return _powerFace(pressed, inner);
        return AnimatedContainer(
          duration: Motion.press,
          width: width,
          height: height,
          decoration: surfaceDecoration(
            isDark: isDark,
            pressed: pressed,
            radius: radius,
            circle: circle,
            glow: accent,
          ),
          child: Center(child: inner),
        );
      },
    );

    if (labelBelow && label != null && circle) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          const SizedBox(height: 8),
          Text(
            label!,
            style: TextStyle(
              color: RemoteColors.textSecondary(isDark),
              fontSize: 13,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
        ],
      );
    }
    return button;
  }

  Widget _content(Color fg) {
    if (labelBelow && circle) {
      return Icon(icon, color: power ? Colors.white : fg, size: iconSize);
    }
    final hasLead = leading != null || icon != null;
    final lead = leading ?? (icon != null ? Icon(icon, color: fg, size: iconSize) : null);
    final text = label == null
        ? null
        : Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          );
    if (horizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasLead) lead!,
          if (hasLead && text != null) const SizedBox(width: 12),
          if (text != null) Flexible(child: text),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasLead) lead!,
        if (hasLead && text != null) const SizedBox(height: 6),
        if (text != null) text,
      ],
    );
  }

  Widget _powerFace(bool pressed, Widget inner) {
    return AnimatedContainer(
      duration: Motion.press,
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.4),
          radius: 0.95,
          colors: [Color(0xFFFF6B6B), Color(0xFFE53935), Color(0xFFB71C1C)],
        ),
        border: Border.all(color: Colors.white.withAlpha(70), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF3B30).withAlpha(pressed ? 200 : 120),
            blurRadius: pressed ? 30 : 22,
            spreadRadius: pressed ? 3 : 1,
          ),
        ],
      ),
      child: Center(child: inner),
    );
  }
}
