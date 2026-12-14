import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/remote_command.dart';
import '../services/ir_service.dart';
import '../services/settings_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import '../widgets/entrance.dart';
import '../widgets/header_bits.dart';
import '../widgets/premium_dpad.dart';
import '../widgets/premium_rocker.dart';
import '../widgets/remote_key.dart';
import 'settings_page.dart';

/// Page 1 — main controls (matches the dark screenshot layout).
class MainRemotePage extends StatelessWidget {
  const MainRemotePage({super.key});

  void _send(RemoteCommand c) => IrService().sendCommand(c.cmd, label: c.label);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ir = IrService();
    final settings = SettingsService();

    return SafeArea(
      bottom: false,
      child: LayoutBuilder(builder: (context, box) {
        // Scale everything with available height so small phones don't overflow.
        const baseH = 720.0;
        final s = (box.maxHeight / baseH).clamp(0.72, 1.15).toDouble();
        final k = s.clamp(0.85, 1.1).toDouble();
        final double dpad = math.min(box.maxWidth * 0.50, 220.0 * s + 20);
        final rockerH = dpad * 0.93;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 84),
          child: ListenableBuilder(
            listenable: Listenable.merge([ir, settings]),
            builder: (context, _) {
              final slot1 = settings.customSlots[0];
              final slot2 = settings.customSlots[1];
              final ready = ir.hasIrEmitter;

              return Column(
                children: [
                  // Header
                  Entrance(
                    index: 0,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Walton TV',
                                style: TextStyle(
                                  color: RemoteColors.textPrimary(isDark),
                                  fontSize: 27,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(children: [
                                _StatusDot(on: ready),
                                const SizedBox(width: 7),
                                Text(
                                  ready ? 'Connected' : 'IR not available',
                                  style: TextStyle(
                                    color: ready ? RemoteColors.connectedGreen : Colors.orangeAccent,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ),
                        const IrChip(),
                        const SizedBox(width: 12),
                        RoundIconButton(
                          icon: Icons.settings_outlined,
                          onTap: () => Navigator.of(context)
                              .push(premiumRoute(const SettingsPage())),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Power & Source
                  Entrance(
                    index: 1,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RemoteKey(
                          power: true,
                          circle: true,
                          labelBelow: true,
                          label: 'Power',
                          icon: Icons.power_settings_new_rounded,
                          iconSize: 34 * k,
                          width: 64 * k,
                          height: 64 * k,
                          onTap: () => _send(WaltonCommands.power),
                        ),
                        RemoteKey(
                          circle: true,
                          labelBelow: true,
                          label: 'Source',
                          icon: Icons.input_rounded,
                          width: 64 * k,
                          height: 64 * k,
                          onTap: () => _send(WaltonCommands.source),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // VOL / D-pad / CH
                  Entrance(
                    index: 2,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        PremiumRocker(
                          label: 'VOL',
                          up: WaltonCommands.volUp,
                          down: WaltonCommands.volDown,
                          height: rockerH,
                        ),
                        PremiumDpad(size: dpad),
                        PremiumRocker(
                          label: 'CH',
                          up: WaltonCommands.chUp,
                          down: WaltonCommands.chDown,
                          height: rockerH,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Mute / Home / Back
                  Entrance(
                    index: 3,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        RemoteKey(
                          circle: true, labelBelow: true, label: 'Mute',
                          icon: Icons.volume_off_rounded,
                          width: 56, height: 56,
                          onTap: () => _send(WaltonCommands.mute),
                        ),
                        RemoteKey(
                          circle: true, labelBelow: true, label: 'Home',
                          icon: Icons.home_rounded,
                          width: 56, height: 56,
                          onTap: () => _send(WaltonCommands.home),
                        ),
                        RemoteKey(
                          circle: true, labelBelow: true, label: 'Back / Recall',
                          icon: Icons.undo_rounded,
                          width: 56, height: 56,
                          onTap: () => _send(WaltonCommands.recallBack),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Custom slots 1 & 2
                  Entrance(
                    index: 4,
                    child: Row(
                      children: [
                        Expanded(
                          child: RemoteKey(
                            horizontal: true,
                            height: 56,
                            radius: 28,
                            fontSize: 17,
                            accent: slot1.accentColor,
                            leading: BrandBadge(color: slot1.accentColor, icon: slot1.icon, solid: false),
                            label: slot1.title,
                            onTap: () => IrService().sendCommand(slot1.irCommand, label: slot1.title),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: RemoteKey(
                            horizontal: true,
                            height: 56,
                            radius: 28,
                            fontSize: 17,
                            accent: slot2.accentColor,
                            leading: BrandBadge(color: slot2.accentColor, icon: slot2.icon),
                            label: slot2.title,
                            onTap: () => IrService().sendCommand(slot2.irCommand, label: slot2.title),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Media
                  Entrance(
                    index: 5,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _media(Icons.fast_rewind_rounded, 'Rewind', 66, WaltonCommands.rewind, isDark),
                        _media(Icons.play_arrow_rounded, 'Play/Pause', 110, WaltonCommands.playPause, isDark, extra: Icons.pause_rounded),
                        _media(Icons.fast_forward_rounded, 'Forward', 66, WaltonCommands.forward, isDark),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      }),
    );
  }

  Widget _media(IconData icon, String label, double w, RemoteCommand c, bool isDark, {IconData? extra}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RemoteKey(
          width: w, height: 50, radius: 25,
          leading: extra == null
              ? Icon(icon, size: 26, color: RemoteColors.textPrimary(isDark))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, size: 26, color: RemoteColors.textPrimary(isDark)),
                  Icon(extra, size: 26, color: RemoteColors.textPrimary(isDark)),
                ]),
          horizontal: true,
          onTap: () => _send(c),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: TextStyle(color: RemoteColors.textSecondary(isDark), fontSize: 13)),
      ],
    );
  }
}

class _StatusDot extends StatefulWidget {
  final bool on;
  const _StatusDot({required this.on});
  @override
  State<_StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<_StatusDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.on ? RemoteColors.connectedGreen : Colors.orangeAccent;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
        width: 9, height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color.withAlpha((60 + 100 * _c.value).round()), blurRadius: 4 + 6 * _c.value, spreadRadius: 1)],
        ),
      ),
    );
  }
}
