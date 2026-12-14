import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/custom_slot.dart';
import '../models/remote_command.dart';
import '../services/haptic_service.dart';
import '../services/ir_service.dart';
import '../services/settings_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import '../widgets/entrance.dart';
import '../widgets/header_bits.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/settings_kit.dart';

const String _appVersion = '1.0.0';
const String _developerName = 'SHIFAT';
const String _developerUrl = 'https://github.com/TRxSHIFAT';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final settings = SettingsService();
    final ir = IrService();
    final sub = RemoteColors.textSecondary(dark);

    return Scaffold(
      backgroundColor: RemoteColors.background(dark),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([settings, ir]),
          builder: (context, _) {
            final slots = settings.customSlots;

            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                Entrance(
                  index: 0,
                  child: Row(
                    children: [
                      RoundIconButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Settings',
                        style: TextStyle(
                          color: RemoteColors.textPrimary(dark),
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Appearance
                Entrance(
                  index: 1,
                  child: SettingsSection(title: 'APPEARANCE', children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: SegmentedPicker<ThemeMode>(
                        value: settings.themeMode,
                        onChanged: settings.setThemeMode,
                        options: const [
                          SegOption(ThemeMode.system, 'System', Icons.brightness_auto_rounded),
                          SegOption(ThemeMode.light, 'Light', Icons.light_mode_rounded),
                          SegOption(ThemeMode.dark, 'Dark', Icons.dark_mode_rounded),
                        ],
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 22),

                // Haptics
                Entrance(
                  index: 2,
                  child: SettingsSection(title: 'HAPTIC FEEDBACK', children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: SegmentedPicker<HapticLevel>(
                        value: settings.haptic,
                        onChanged: (l) {
                          settings.setHaptic(l);
                          HapticService.preview();
                        },
                        options: const [
                          SegOption(HapticLevel.off, 'Off'),
                          SegOption(HapticLevel.light, 'Light'),
                          SegOption(HapticLevel.medium, 'Medium'),
                          SegOption(HapticLevel.strong, 'Strong'),
                        ],
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 22),

                // Custom buttons
                Entrance(
                  index: 3,
                  child: SettingsSection(title: 'CUSTOM BUTTONS', children: [
                    for (final s in slots)
                      SettingRow(
                        leading: IconTile(icon: s.icon, color: s.accentColor),
                        title: s.title,
                        subtitle:
                            '${s.location}  •  IR ${s.hex}${s.isEdited ? '  •  edited' : ''}',
                        trailing: Icon(Icons.chevron_right_rounded, color: sub),
                        onTap: () => _editSlot(context, s),
                      ),
                  ]),
                ),
                const SizedBox(height: 22),

                // IR tools
                Entrance(
                  index: 4,
                  child: SettingsSection(title: 'IR BLASTER', children: [
                    SettingRow(
                      leading: IconTile(
                        icon: Icons.sensors_rounded,
                        color: ir.hasIrEmitter ? RemoteColors.connectedGreen : Colors.orangeAccent,
                      ),
                      title: ir.hasIrEmitter ? 'IR blaster detected' : 'IR blaster not found',
                      subtitle: ir.hasIrEmitter
                          ? '38 kHz  •  NEC  •  LSB first'
                          : 'This phone has no IR emitter',
                    ),
                    SettingRow(
                      leading: const IconTile(icon: Icons.bolt_rounded, color: RemoteColors.irBlue),
                      title: 'Send test signal',
                      subtitle: 'Transmits Power (0x00) to the TV',
                      trailing: Icon(Icons.chevron_right_rounded, color: sub),
                      onTap: () async {
                        final ok = await ir.sendTest();
                        if (!context.mounted) return;
                        _toast(
                          context,
                          ok
                              ? 'Test signal sent'
                              : 'Failed: ${ir.logs.isNotEmpty ? ir.logs.first.error ?? 'unknown error' : 'unknown error'}',
                        );
                      },
                    ),
                    _ActivityLog(logs: ir.logs, onClear: ir.clearLogs),
                  ]),
                ),
                const SizedBox(height: 22),

                // Backup
                Entrance(
                  index: 5,
                  child: SettingsSection(title: 'BACKUP', children: [
                    SettingRow(
                      leading: const IconTile(icon: Icons.upload_rounded, color: Color(0xFF43A047)),
                      title: 'Export configuration',
                      subtitle: 'Copy settings and buttons as text',
                      trailing: Icon(Icons.chevron_right_rounded, color: sub),
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: settings.exportJson()));
                        if (context.mounted) _toast(context, 'Copied to clipboard');
                      },
                    ),
                    SettingRow(
                      leading: const IconTile(icon: Icons.download_rounded, color: Color(0xFF8E24AA)),
                      title: 'Import configuration',
                      subtitle: 'Paste a previously exported backup',
                      trailing: Icon(Icons.chevron_right_rounded, color: sub),
                      onTap: () => _import(context),
                    ),
                    SettingRow(
                      leading: const IconTile(icon: Icons.restart_alt_rounded, color: Colors.redAccent),
                      title: 'Reset everything',
                      titleColor: Colors.redAccent,
                      subtitle: 'Theme, haptics and all custom buttons',
                      onTap: () => _confirmReset(context),
                    ),
                  ]),
                ),
                const SizedBox(height: 22),

                // About
                Entrance(index: 6, child: const _AboutCard()),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editSlot(BuildContext context, CustomSlot slot) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SlotEditor(slot: slot),
    );
  }

  Future<void> _import(BuildContext context) async {
    final ctl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import configuration'),
        content: TextField(
          controller: ctl,
          maxLines: 8,
          minLines: 4,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          decoration: const InputDecoration(
            hintText: 'Paste exported text here',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final d = await Clipboard.getData(Clipboard.kTextPlain);
              ctl.text = d?.text ?? '';
            },
            child: const Text('Paste'),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctl.text), child: const Text('Import')),
        ],
      ),
    );
    ctl.dispose();
    if (text == null || !context.mounted) return;
    final ok = SettingsService().importJson(text);
    _toast(context, ok ? 'Configuration imported' : 'That is not a valid backup');
  }

  Future<void> _confirmReset(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset everything?'),
        content: const Text('Theme, haptics and all six custom buttons go back to their defaults.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await SettingsService().resetAll();
      if (context.mounted) _toast(context, 'Everything reset');
    }
  }
}

/// Collapsible list of the most recent transmissions.
class _ActivityLog extends StatefulWidget {
  final List<IrLogEntry> logs;
  final VoidCallback onClear;
  const _ActivityLog({required this.logs, required this.onClear});

  @override
  State<_ActivityLog> createState() => _ActivityLogState();
}

class _ActivityLogState extends State<_ActivityLog> {
  bool _open = false;

  String _t(DateTime d) {
    String p(int v) => v.toString().padLeft(2, '0');
    return '${p(d.hour)}:${p(d.minute)}:${p(d.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sub = RemoteColors.textSecondary(dark);
    final shown = widget.logs.take(8).toList();

    return Column(
      children: [
        SettingRow(
          leading: const IconTile(icon: Icons.history_rounded, color: Color(0xFFFF9800)),
          title: 'Activity log',
          subtitle: widget.logs.isEmpty ? 'Nothing sent yet' : '${widget.logs.length} recent signals',
          trailing: AnimatedRotation(
            turns: _open ? 0.25 : 0,
            duration: Motion.press,
            child: Icon(Icons.chevron_right_rounded, color: sub),
          ),
          onTap: () => setState(() => _open = !_open),
        ),
        AnimatedSize(
          duration: Motion.page,
          curve: Motion.smooth,
          alignment: Alignment.topCenter,
          child: !_open || shown.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    children: [
                      for (final e in shown)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Icon(
                                e.ok ? Icons.check_circle_rounded : Icons.error_rounded,
                                size: 17,
                                color: e.ok ? RemoteColors.connectedGreen : Colors.redAccent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  e.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: RemoteColors.textPrimary(dark),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Text(
                                '${e.frame}  ${_t(e.time)}',
                                style: TextStyle(color: sub, fontSize: 11.5, fontFamily: 'monospace'),
                              ),
                            ],
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(onPressed: widget.onClear, child: const Text('Clear')),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: surfaceDecoration(isDark: dark, radius: 26),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: RemoteColors.irBlue.withAlpha(150), width: 2),
              boxShadow: [BoxShadow(color: RemoteColors.irBlue.withAlpha(60), blurRadius: 20)],
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/developer_profile.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.person_rounded,
                  size: 44,
                  color: RemoteColors.textSecondary(dark),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Walton TV Remote',
            style: TextStyle(
              color: RemoteColors.textPrimary(dark),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Version $_appVersion  •  Offline  •  No ads',
            style: TextStyle(color: RemoteColors.textSecondary(dark), fontSize: 13),
          ),
          const SizedBox(height: 16),
          PressableScale(
            onTap: () => IrService().openUrl(_developerUrl),
            builder: (_, pressed) => AnimatedContainer(
              duration: Motion.press,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: RemoteColors.irBlue.withAlpha(pressed ? 60 : 32),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.code_rounded, size: 18, color: RemoteColors.irBlue),
                  SizedBox(width: 8),
                  Text(
                    'Developed by $_developerName',
                    style: TextStyle(
                      color: RemoteColors.irBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) =>
      next.copyWith(text: next.text.toUpperCase());
}

/// Bottom sheet to rename a custom button, pick its IR code and icon.
class _SlotEditor extends StatefulWidget {
  final CustomSlot slot;
  const _SlotEditor({required this.slot});

  @override
  State<_SlotEditor> createState() => _SlotEditorState();
}

class _SlotEditorState extends State<_SlotEditor> {
  late final TextEditingController _name = TextEditingController(text: widget.slot.title);
  late final TextEditingController _hex = TextEditingController(
    text: widget.slot.irCommand.toRadixString(16).padLeft(2, '0').toUpperCase(),
  );
  late String _icon = widget.slot.iconKey;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _hex.dispose();
    super.dispose();
  }

  int? get _cmd {
    final v = int.tryParse(_hex.text.trim(), radix: 16);
    return (v != null && v >= 0 && v <= 0xFF) ? v : null;
  }

  Future<void> _pickKnown() async {
    final picked = await showModalBottomSheet<RemoteCommand>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.7,
        child: ListView(
          children: [
            for (final c in WaltonCommands.all)
              ListTile(
                title: Text(c.label),
                trailing: Text(c.hex, style: const TextStyle(fontFamily: 'monospace')),
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _hex.text = picked.cmd.toRadixString(16).padLeft(2, '0').toUpperCase();
        _error = null;
      });
    }
  }

  void _save() {
    final cmd = _cmd;
    if (cmd == null) {
      setState(() => _error = 'Enter a hex code from 00 to FF');
      return;
    }
    SettingsService().updateSlot(widget.slot.index, title: _name.text, cmd: cmd, icon: _icon);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sub = RemoteColors.textSecondary(dark);
    final cmd = _cmd;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Edit button ${widget.slot.index}',
              style: TextStyle(
                color: RemoteColors.textPrimary(dark),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              maxLength: 16,
              decoration: const InputDecoration(
                labelText: 'Button name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _hex,
                    maxLength: 2,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
                      _UpperCase(),
                    ],
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      labelText: 'IR code (hex)',
                      prefixText: '0x ',
                      errorText: _error,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    cmd == null ? '--------' : irFrameHex(cmd),
                    style: TextStyle(color: sub, fontFamily: 'monospace', fontSize: 13),
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Unused:', style: TextStyle(color: sub, fontSize: 13)),
                for (final c in WaltonCommands.freeCodes)
                  ActionChip(
                    label: Text(hexByte(c)),
                    onPressed: () => setState(() {
                      _hex.text = c.toRadixString(16).padLeft(2, '0').toUpperCase();
                      _error = null;
                    }),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.list_rounded, size: 18),
                  label: const Text('Known commands'),
                  onPressed: _pickKnown,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Icon', style: TextStyle(color: sub, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final e in CustomSlot.icons.entries)
                  GestureDetector(
                    onTap: () => setState(() => _icon = e.key),
                    child: AnimatedContainer(
                      duration: Motion.press,
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: _icon == e.key
                            ? widget.slot.accentColor.withAlpha(50)
                            : RemoteColors.hairline(dark),
                        border: Border.all(
                          color: _icon == e.key ? widget.slot.accentColor : Colors.transparent,
                          width: 1.6,
                        ),
                      ),
                      child: Icon(
                        e.value,
                        color: _icon == e.key ? widget.slot.accentColor : sub,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: cmd == null
                      ? null
                      : () => IrService().sendCommand(cmd, label: _name.text.trim().isEmpty ? 'Test' : _name.text.trim()),
                  icon: const Icon(Icons.sensors_rounded, size: 18),
                  label: const Text('Test'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    SettingsService().resetSlot(widget.slot.index);
                    Navigator.pop(context);
                  },
                  child: const Text('Reset'),
                ),
                const Spacer(),
                FilledButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
