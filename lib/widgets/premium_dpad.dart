import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/remote_command.dart';
import '../services/haptic_service.dart';
import '../services/ir_service.dart';
import '../theme/app_colors.dart';
import '../theme/tokens.dart';

enum _Zone { up, down, left, right, ok }

/// Circular D-pad. One hit-test surface, so the pressed quadrant lights up
/// as a wedge. Arrows repeat while held; OK fires once.
class PremiumDpad extends StatefulWidget {
  final double size;
  const PremiumDpad({super.key, required this.size});

  @override
  State<PremiumDpad> createState() => _PremiumDpadState();
}

class _PremiumDpadState extends State<PremiumDpad>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow =
      AnimationController(vsync: this, duration: Motion.press, reverseDuration: Motion.release);
  _Zone? _zone;
  bool _repeated = false;
  Timer? _hold;
  Timer? _rep;

  static const double _okFraction = 0.37; // OK radius / outer radius

  _Zone _hit(Offset p) {
    final c = Offset(widget.size / 2, widget.size / 2);
    final d = p - c;
    if (d.distance < widget.size / 2 * _okFraction) return _Zone.ok;
    final a = math.atan2(d.dy, d.dx); // -pi..pi, 0 = right
    if (a >= -math.pi / 4 && a < math.pi / 4) return _Zone.right;
    if (a >= math.pi / 4 && a < 3 * math.pi / 4) return _Zone.down;
    if (a >= -3 * math.pi / 4 && a < -math.pi / 4) return _Zone.up;
    return _Zone.left;
  }

  RemoteCommand _cmd(_Zone z) {
    switch (z) {
      case _Zone.up:
        return WaltonCommands.up;
      case _Zone.down:
        return WaltonCommands.down;
      case _Zone.left:
        return WaltonCommands.left;
      case _Zone.right:
        return WaltonCommands.right;
      case _Zone.ok:
        return WaltonCommands.ok;
    }
  }

  void _fire(_Zone z) {
    if (z == _Zone.ok) {
      HapticService.triggerOkFeedback();
    } else {
      HapticService.triggerDpadFeedback();
    }
    final c = _cmd(z);
    IrService().sendCommand(c.cmd, label: c.label);
  }

  void _down(TapDownDetails d) {
    final z = _hit(d.localPosition);
    setState(() => _zone = z);
    _glow.forward();
    _repeated = false;
    if (z != _Zone.ok) {
      _hold = Timer(Motion.holdDelay, () {
        _repeated = true;
        _fire(z);
        _rep = Timer.periodic(Motion.holdRepeat, (_) => _fire(z));
      });
    }
  }

  void _release() {
    _hold?.cancel();
    _rep?.cancel();
    _glow.reverse();
  }

  void _up(TapUpDetails _) {
    final z = _zone;
    final wasRepeating = _repeated;
    _release();
    if (z != null && !wasRepeating) _fire(z);
  }

  @override
  void dispose() {
    _hold?.cancel();
    _rep?.cancel();
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final s = widget.size;
    final fg = RemoteColors.textPrimary(isDark);

    return GestureDetector(
      onTapDown: _down,
      onTapUp: _up,
      onTapCancel: _release,
      child: SizedBox(
        width: s,
        height: s,
        child: Stack(
          children: [
            // Base disc
            Positioned.fill(
              child: DecoratedBox(
                decoration: surfaceDecoration(isDark: isDark, circle: true),
              ),
            ),
            // Pressed wedge highlight
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _glow,
                builder: (_, __) => CustomPaint(
                  painter: _WedgePainter(
                    zone: _zone,
                    t: Curves.easeOut.transform(_glow.value),
                    okFraction: _okFraction,
                    color: isDark ? Colors.white : const Color(0xFF2979FF),
                    isDark: isDark,
                  ),
                ),
              ),
            ),
            // Arrows
            Align(alignment: const Alignment(0, -0.68), child: _arrow(Icons.keyboard_arrow_up_rounded, fg)),
            Align(alignment: const Alignment(0, 0.68), child: _arrow(Icons.keyboard_arrow_down_rounded, fg)),
            Align(alignment: const Alignment(-0.68, 0), child: _arrow(Icons.keyboard_arrow_left_rounded, fg)),
            Align(alignment: const Alignment(0.68, 0), child: _arrow(Icons.keyboard_arrow_right_rounded, fg)),
            // OK
            Center(
              child: AnimatedBuilder(
                animation: _glow,
                builder: (_, __) {
                  final pressed = _zone == _Zone.ok ? _glow.value : 0.0;
                  return Transform.scale(
                    scale: 1 - 0.06 * pressed,
                    child: Container(
                      width: s * _okFraction,
                      height: s * _okFraction,
                      decoration: surfaceDecoration(
                        isDark: isDark,
                        circle: true,
                        pressed: pressed > 0.4,
                        glow: const Color(0xFF2979FF),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'OK',
                        style: TextStyle(
                          color: fg,
                          fontSize: s * 0.095,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _arrow(IconData i, Color c) => Icon(i, color: c, size: widget.size * 0.17);
}

class _WedgePainter extends CustomPainter {
  final _Zone? zone;
  final double t;
  final double okFraction;
  final Color color;
  final bool isDark;

  _WedgePainter({
    required this.zone,
    required this.t,
    required this.okFraction,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (zone == null || zone == _Zone.ok || t <= 0.01) return;
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final inner = r * okFraction;
    final mid = switch (zone!) {
      _Zone.right => 0.0,
      _Zone.down => math.pi / 2,
      _Zone.left => math.pi,
      _Zone.up => -math.pi / 2,
      _Zone.ok => 0.0,
    };
    final start = mid - math.pi / 4;
    const sweep = math.pi / 2;

    final path = Path()
      ..arcTo(Rect.fromCircle(center: c, radius: r - 1), start, sweep, false)
      ..arcTo(Rect.fromCircle(center: c, radius: inner), start + sweep, -sweep, false)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = color.withAlpha(((isDark ? 34 : 40) * t).round()),
    );
  }

  @override
  bool shouldRepaint(_WedgePainter o) => o.zone != zone || o.t != t || o.color != color;
}
