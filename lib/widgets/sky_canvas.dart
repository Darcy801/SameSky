import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/sky_entry.dart';
import '../theme/sky_theme.dart';
import '../utils/dates.dart';

/// 整页的天空背景：心情决定色系，当地时间决定白天或夜晚。
class SkyCanvas extends StatelessWidget {
  const SkyCanvas({
    super.key,
    required this.mood,
    required this.night,
    required this.child,
  });

  final Mood? mood;
  final bool night;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: skyGradient(mood, night: night),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _SkyPainter(night: night)),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.night});

  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    if (night) {
      final starPaint = Paint();
      for (var i = 0; i < 28; i++) {
        final x = ((stableHash('star-x-$i') % 1000) / 1000) * size.width;
        final y = ((stableHash('star-y-$i') % 1000) / 1000) * size.height * 0.72;
        final radius = 0.7 + (i % 3) * 0.45;
        starPaint.color = Colors.white.withValues(alpha: 0.22 + (i % 4) * 0.12);
        canvas.drawCircle(Offset(x, y), radius, starPaint);
      }

      // 三颗稍亮的星，带一点模糊光晕，夜里抬头的感觉。
      for (var i = 0; i < 3; i++) {
        final x = size.width * (0.22 + i * 0.28);
        final y = size.height * (0.16 + (i % 2) * 0.12);
        final halo = Paint()
          ..color = Colors.white.withValues(alpha: 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        canvas.drawCircle(Offset(x, y), 4.2, halo);
        canvas.drawCircle(
          Offset(x, y),
          1.2,
          Paint()..color = Colors.white.withValues(alpha: 0.85),
        );
      }

      return;
    }

    _glow(
      canvas,
      center: Offset(size.width * 0.88, -20),
      radius: 150,
      color: const Color(0xFFFFE9BC).withValues(alpha: 0.75),
    );
    _glow(
      canvas,
      center: Offset(-30, size.height * 0.42),
      radius: 180,
      color: Colors.white.withValues(alpha: 0.55),
    );
    // 右下角一层很淡的玫瑰色，和左侧的暖光凑成对。
    _glow(
      canvas,
      center: Offset(size.width * 0.95, size.height * 0.8),
      radius: 175,
      color: const Color(0xFFF8D9E6).withValues(alpha: 0.4),
    );

    // 几粒几乎看不见的光尘，白天也有呼吸感。
    final dust = Paint();
    for (var i = 0; i < 9; i++) {
      final x = ((stableHash('dust-x-$i') % 1000) / 1000) * size.width;
      final y = ((stableHash('dust-y-$i') % 1000) / 1000) * size.height * 0.55;
      dust.color = Colors.white.withValues(alpha: 0.42 + (i % 3) * 0.1);
      canvas.drawCircle(Offset(x, y), 1.1 + (i % 2) * 0.5, dust);
    }

    final cloud = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.18, size.height * 0.2),
        width: size.width * 0.5,
        height: 54,
      ),
      cloud,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.82, size.height * 0.36),
        width: size.width * 0.34,
        height: 40,
      ),
      cloud..color = Colors.white.withValues(alpha: 0.34),
    );
  }

  void _glow(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
        stops: const [0, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) =>
      oldDelegate.night != night;
}

/// 一点点漂浮感：让首页的心情图标缓慢上下浮动。
class Floating extends StatefulWidget {
  const Floating({super.key, required this.child, this.duration = const Duration(seconds: 5), this.offset = 4});

  final Widget child;
  final Duration duration;
  final double offset;

  @override
  State<Floating> createState() => _FloatingState();
}

class _FloatingState extends State<Floating> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = math.sin(_controller.value * math.pi);
        return Transform.translate(
          offset: Offset(0, -t * widget.offset),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
