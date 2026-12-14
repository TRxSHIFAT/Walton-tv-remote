import 'package:flutter/material.dart';
import '../models/remote_command.dart';
import '../services/haptic_service.dart';
import '../services/ir_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import 'pressable_scale.dart';

/// Vertical pill with + / label / − (VOL, CH). Both halves repeat on hold.
class PremiumRocker extends StatelessWidget {
  final String label;
  final RemoteCommand up;
  final RemoteCommand down;
  final double width;
  final double height;

  const PremiumRocker({
    super.key,
    required this.label,
    required this.up,
    required this.down,
    this.width = 56,
    this.height = 180,
  });

  void _send(RemoteCommand c) => IrService().sendCommand(c.cmd, label: c.label);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = RemoteColors.textPrimary(isDark);
    final sub = RemoteColors.textSecondary(isDark);

    return Container(
      width: width,
      height: height,
      decoration: surfaceDecoration(isDark: isDark, radius: width / 2),
      child: Column(
        children: [
          Expanded(child: _half(Icons.add_rounded, up, fg, isDark, top: true)),
          Text(
            label,
            style: TextStyle(
              color: sub,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
            ),
          ),
          Expanded(child: _half(Icons.remove_rounded, down, fg, isDark, top: false)),
        ],
      ),
    );
  }

  Widget _half(IconData icon, RemoteCommand c, Color fg, bool isDark, {required bool top}) {
    return PressableScale(
      repeatOnHold: true,
      pressedScale: 0.9,
      onHaptic: HapticService.triggerButtonFeedback,
      onTap: () => _send(c),
      builder: (context, pressed) {
        return AnimatedContainer(
          duration: Motion.press,
          decoration: BoxDecoration(
            color: pressed
                ? (isDark ? const Color(0x1FFFFFFF) : const Color(0x1A2979FF))
                : Colors.transparent,
            borderRadius: BorderRadius.vertical(
              top: top ? Radius.circular(width / 2) : Radius.zero,
              bottom: top ? Radius.zero : Radius.circular(width / 2),
            ),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: fg, size: 28),
        );
      },
    );
  }
}
