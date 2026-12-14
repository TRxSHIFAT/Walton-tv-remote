import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Spring press feedback + optional hold-to-repeat.
/// Tap fires on release (so swiping the pager never sends a command).
/// With [repeatOnHold], holding > 350ms fires repeatedly every 110ms.
class PressableScale extends StatefulWidget {
  final Widget Function(BuildContext context, bool pressed) builder;
  final VoidCallback onTap;
  final VoidCallback? onHaptic;
  final bool repeatOnHold;
  final double pressedScale;

  const PressableScale({
    super.key,
    required this.builder,
    required this.onTap,
    this.onHaptic,
    this.repeatOnHold = false,
    this.pressedScale = 0.94,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Motion.press,
    reverseDuration: Motion.release,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: widget.pressedScale,
  ).animate(CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
    reverseCurve: Motion.spring,
  ));

  bool _pressed = false;
  bool _repeated = false;
  Timer? _holdTimer;
  Timer? _repeatTimer;

  void _fire() {
    widget.onHaptic?.call();
    widget.onTap();
  }

  void _down(TapDownDetails _) {
    setState(() => _pressed = true);
    _c.forward();
    _repeated = false;
    if (widget.repeatOnHold) {
      _holdTimer = Timer(Motion.holdDelay, () {
        _repeated = true;
        _fire();
        _repeatTimer = Timer.periodic(Motion.holdRepeat, (_) => _fire());
      });
    }
  }

  void _stop() {
    _holdTimer?.cancel();
    _repeatTimer?.cancel();
    if (_pressed) {
      setState(() => _pressed = false);
      _c.reverse();
    }
  }

  void _up(TapUpDetails _) {
    final wasRepeating = _repeated;
    _stop();
    if (!wasRepeating) _fire();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _repeatTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down,
      onTapUp: _up,
      onTapCancel: _stop,
      child: ScaleTransition(
        scale: _scale,
        child: widget.builder(context, _pressed),
      ),
    );
  }
}
