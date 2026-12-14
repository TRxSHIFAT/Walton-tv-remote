import 'package:flutter/material.dart';
import '../services/ir_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import 'pressable_scale.dart';
import '../services/haptic_service.dart';

/// Round icon button used in headers (gear, back).
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  const RoundIconButton({super.key, required this.icon, required this.onTap, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PressableScale(
      onTap: onTap,
      onHaptic: HapticService.triggerButtonFeedback,
      builder: (_, pressed) => AnimatedContainer(
        duration: Motion.press,
        width: size,
        height: size,
        decoration: surfaceDecoration(isDark: isDark, circle: true, pressed: pressed),
        child: Icon(icon, size: 22, color: RemoteColors.textSecondary(isDark)),
      ),
    );
  }
}

/// "IR" chip that pulses while a command is being transmitted.
class IrChip extends StatelessWidget {
  const IrChip({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ir = IrService();
    return ListenableBuilder(
      listenable: ir,
      builder: (_, __) {
        final active = ir.transmissionState == IrTransmissionState.sending ||
            ir.transmissionState == IrTransmissionState.success;
        final color = RemoteColors.irBlue;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1B1F2A) : const Color(0xFFF7F9FC),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: active ? color : (isDark ? const Color(0x1AFFFFFF) : const Color(0x14000000)),
            ),
            boxShadow: [
              if (active) BoxShadow(color: color.withAlpha(110), blurRadius: 16, spreadRadius: 1),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: active ? 1.25 : 1.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutBack,
                child: Icon(Icons.sensors_rounded, size: 20, color: color),
              ),
              const SizedBox(width: 8),
              Text(
                'IR',
                style: TextStyle(
                  color: RemoteColors.textPrimary(isDark),
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Small colored badge for app-style buttons (YouTube, IP TV…).
class BrandBadge extends StatelessWidget {
  final Color color;
  final IconData icon;
  final bool solid;
  const BrandBadge({super.key, required this.color, required this.icon, this.solid = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 30,
      decoration: BoxDecoration(
        color: solid ? color : color.withAlpha(38),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 20, color: solid ? Colors.white : color),
    );
  }
}
