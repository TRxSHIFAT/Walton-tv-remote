import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';
import 'pressable_scale.dart';

/// Titled card that groups related settings rows.
class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SettingsSection({super.key, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(Divider(height: 1, thickness: 1, indent: 66, color: RemoteColors.hairline(dark)));
      }
      rows.add(children[i]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 0, 10),
          child: Text(
            title,
            style: TextStyle(
              color: RemoteColors.textSecondary(dark),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
            ),
          ),
        ),
        Container(
          decoration: surfaceDecoration(isDark: dark, radius: 26),
          clipBehavior: Clip.antiAlias,
          child: Column(children: rows),
        ),
      ],
    );
  }
}

/// Rounded-square icon used at the start of a row.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  const IconTile({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

/// A tappable settings row: tile, title, subtitle, trailing widget.
class SettingRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  const SettingRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget body(bool pressed) => AnimatedContainer(
          duration: Motion.press,
          color: pressed ? RemoteColors.hairline(dark) : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: titleColor ?? RemoteColors.textPrimary(dark),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(color: RemoteColors.textSecondary(dark), fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        );

    if (onTap == null) return body(false);
    return PressableScale(
      pressedScale: 0.985,
      onTap: onTap!,
      builder: (_, pressed) => body(pressed),
    );
  }
}

class SegOption<T> {
  final T value;
  final String label;
  final IconData? icon;
  const SegOption(this.value, this.label, [this.icon]);
}

/// Segmented control with a sliding thumb.
class SegmentedPicker<T> extends StatelessWidget {
  final List<SegOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  const SegmentedPicker({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final n = options.length;
    final sel = options.indexWhere((o) => o.value == value).clamp(0, n - 1).toInt();

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF14161C) : const Color(0xFFE8EDF4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / n;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: Motion.page,
              curve: Motion.smooth,
              left: w * sel,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2F8BFF), Color(0xFF1565F5)],
                  ),
                  boxShadow: const [
                    BoxShadow(color: Color(0x552979FF), blurRadius: 12, offset: Offset(0, 3)),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < n; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onChanged(options[i].value),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: Motion.press,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: i == sel ? Colors.white : RemoteColors.textSecondary(dark),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (options[i].icon != null) ...[
                                Icon(options[i].icon, size: 17,
                                    color: i == sel ? Colors.white : RemoteColors.textSecondary(dark)),
                                const SizedBox(width: 6),
                              ],
                              Flexible(child: Text(options[i].label, maxLines: 1, overflow: TextOverflow.ellipsis)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
