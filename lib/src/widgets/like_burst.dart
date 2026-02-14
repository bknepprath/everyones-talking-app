import 'dart:math' as math;

import 'package:flutter/material.dart';

class LikeBurst extends StatefulWidget {
  const LikeBurst({
    super.key,
    required this.child,
    required this.burstKey,
    this.color = const Color(0xFFFF3B6B),
  });

  /// Change this value to trigger a new burst.
  final int burstKey;
  final Widget child;
  final Color color;

  @override
  State<LikeBurst> createState() => _LikeBurstState();
}

class _LikeBurstState extends State<LikeBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  int _lastKey = 0;

  @override
  void initState() {
    super.initState();
    _lastKey = widget.burstKey;
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant LikeBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burstKey != _lastKey) {
      _lastKey = widget.burstKey;
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            child!,
            IgnorePointer(
              child: CustomPaint(
                size: const Size(56, 56),
                painter: _BurstPainter(
                  t: Curves.easeOutCubic.transform(_c.value),
                  color: widget.color,
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;

    final center = Offset(size.width / 2, size.height / 2);
    final opacity = (1 - t).clamp(0.0, 1.0);
    final ringR = lerpDouble(10, 24, t)!;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = lerpDouble(3, 1, t)!
      ..color = color.withOpacity(opacity * 0.55);
    canvas.drawCircle(center, ringR, ringPaint);

    final dotPaint = Paint()..color = color.withOpacity(opacity * 0.9);
    final count = 8;
    final spread = lerpDouble(10, 26, t)!;
    for (var i = 0; i < count; i++) {
      final a = (i / count) * math.pi * 2;
      final wobble = math.sin((t * 3 + i) * 2) * 1.2;
      final p = center +
          Offset(math.cos(a), math.sin(a)) * (spread + wobble);
      final r = lerpDouble(3.5, 1.2, t)!;
      canvas.drawCircle(p, r, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.color != color;
  }
}

double? lerpDouble(num? a, num? b, double t) {
  if (a == null && b == null) return null;
  a ??= 0.0;
  b ??= 0.0;
  return a * (1.0 - t) + b * t;
}

