import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Pager indicator whose active pill stretches and follows the scroll.
class PageDots extends StatelessWidget {
  final PageController controller;
  final int count;
  const PageDots({super.key, required this.controller, required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final on = RemoteColors.textPrimary(isDark);
    final off = RemoteColors.textSecondary(isDark).withAlpha(90);

    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final page = controller.hasClients ? (controller.page ?? 0.0) : 0.0;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(count, (i) {
            final t = (1 - (page - i).abs()).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8 + 14 * t,
              height: 8,
              decoration: BoxDecoration(
                color: Color.lerp(off, on, t),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        );
      },
    );
  }
}
