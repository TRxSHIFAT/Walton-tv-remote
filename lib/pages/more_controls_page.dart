import 'package:flutter/material.dart';
import '../models/remote_command.dart';
import '../services/ir_service.dart';
import '../services/settings_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import '../widgets/entrance.dart';
import '../widgets/header_bits.dart';
import '../widgets/remote_key.dart';
import 'settings_page.dart';

/// Page 2 — additional TV functions (matches the light screenshot layout).
class MoreControlsPage extends StatelessWidget {
  final VoidCallback onBack;
  const MoreControlsPage({super.key, required this.onBack});

  void _send(RemoteCommand c) => IrService().sendCommand(c.cmd, label: c.label);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = SettingsService();

    Widget row(List<Widget> cells, {double gap = 12}) {
      final out = <Widget>[];
      for (var i = 0; i < cells.length; i++) {
        if (i > 0) out.add(SizedBox(width: gap));
        out.add(Expanded(child: cells[i]));
      }
      return Row(children: out);
    }

    Widget tile(IconData icon, String label, RemoteCommand c) => RemoteKey(
          icon: icon, label: label, height: 74, radius: 22, fontSize: 14,
          onTap: () => _send(c),
        );

    Widget wide({required Widget lead, required String label, required VoidCallback onTap, Color? accent}) =>
        RemoteKey(
          horizontal: true, height: 62, radius: 26, fontSize: 17,
          leading: lead, label: label, accent: accent, onTap: onTap,
        );

    Widget digit(RemoteCommand c) => RemoteKey(
          label: c.label, height: 58, radius: 20, fontSize: 24,
          onTap: () => _send(c),
        );

    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) {
          final slots = settings.customSlots;
          final videoPlayer = slots[2];
          final tvMenuSettings = slots[3];
          final localSend = slots[4];
          final movie = slots[5];

          void sendSlot(dynamic slot) =>
              IrService().sendCommand(slot.irCommand, label: slot.title);

          final iconColor = RemoteColors.textPrimary(isDark);

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
            child: Column(
              children: [
                Entrance(
                  index: 0,
                  child: Row(
                    children: [
                      RoundIconButton(icon: Icons.chevron_left_rounded, onTap: onBack),
                      Expanded(
                        child: Column(
                          children: [
                            Text('More Controls',
                                style: TextStyle(
                                    color: RemoteColors.textPrimary(isDark),
                                    fontSize: 25,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('Additional TV Functions',
                                style: TextStyle(
                                    color: RemoteColors.textSecondary(isDark), fontSize: 14)),
                          ],
                        ),
                      ),
                      RoundIconButton(
                        icon: Icons.settings_outlined,
                        onTap: () => Navigator.of(context).push(premiumRoute(const SettingsPage())),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Entrance(
                  index: 1,
                  child: row([
                    tile(Icons.image_outlined, 'Picture', WaltonCommands.picture),
                    tile(Icons.volume_up_rounded, 'Sound', WaltonCommands.sound),
                    tile(Icons.subtitles_outlined, 'Subtitle', WaltonCommands.subtitle),
                    tile(Icons.nightlight_round, 'Sleep', WaltonCommands.sleep),
                  ], gap: 10),
                ),
                const SizedBox(height: 12),
                Entrance(
                  index: 2,
                  child: row([
                    tile(Icons.info_outline_rounded, 'Display', WaltonCommands.display),
                    tile(Icons.menu_rounded, 'Menu', WaltonCommands.menu),
                    tile(Icons.logout_rounded, 'Exit', WaltonCommands.exit),
                  ]),
                ),
                const SizedBox(height: 14),
                Entrance(
                  index: 3,
                  child: Column(children: [
                    row([digit(WaltonCommands.num1), digit(WaltonCommands.num2), digit(WaltonCommands.num3)]),
                    const SizedBox(height: 10),
                    row([digit(WaltonCommands.num4), digit(WaltonCommands.num5), digit(WaltonCommands.num6)]),
                    const SizedBox(height: 10),
                    row([digit(WaltonCommands.num7), digit(WaltonCommands.num8), digit(WaltonCommands.num9)]),
                    const SizedBox(height: 10),
                    row([
                      RemoteKey(label: 'Display', height: 58, radius: 20, fontSize: 15,
                          onTap: () => _send(WaltonCommands.display)),
                      digit(WaltonCommands.num0),
                      RemoteKey(label: 'Back / Recall', height: 58, radius: 20, fontSize: 15,
                          onTap: () => _send(WaltonCommands.recallBack)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 14),
                Entrance(
                  index: 4,
                  child: row([
                    tile(Icons.folder_open_rounded, 'File Manager', WaltonCommands.fileManager),
                    tile(Icons.usb_rounded, 'HDMI', WaltonCommands.hdmi),
                    tile(Icons.radio_button_checked_rounded, 'AV', WaltonCommands.av),
                    tile(Icons.desktop_windows_outlined, 'VGA', WaltonCommands.vga),
                  ], gap: 10),
                ),
                const SizedBox(height: 14),
                Entrance(
                  index: 5,
                  child: Column(children: [
                    row([
                      wide(
                        lead: const BrandBadge(color: Color(0xFFFF0000), icon: Icons.play_arrow_rounded),
                        label: 'YouTube',
                        accent: const Color(0xFFFF0000),
                        onTap: () => _send(WaltonCommands.youtube), // IR 0x60 only
                      ),
                      wide(
                        lead: BrandBadge(color: videoPlayer.accentColor, icon: Icons.play_arrow_rounded),
                        label: videoPlayer.title,
                        accent: videoPlayer.accentColor,
                        onTap: () => sendSlot(videoPlayer),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    row([
                      wide(
                        lead: Icon(localSend.icon, color: localSend.accentColor, size: 28),
                        label: localSend.title,
                        accent: localSend.accentColor,
                        onTap: () => sendSlot(localSend),
                      ),
                      wide(
                        lead: Icon(movie.icon, color: movie.accentColor, size: 28),
                        label: movie.title,
                        accent: movie.accentColor,
                        onTap: () => sendSlot(movie),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    row([
                      wide(
                        lead: Icon(Icons.settings_outlined, color: iconColor, size: 26),
                        label: 'TV Settings',
                        onTap: () => _send(WaltonCommands.tvSettings), // IR 0x90
                      ),
                      wide(
                        lead: Icon(tvMenuSettings.icon, color: iconColor, size: 26),
                        label: tvMenuSettings.title,
                        onTap: () => sendSlot(tvMenuSettings),
                      ),
                    ]),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
