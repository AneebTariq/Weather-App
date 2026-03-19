import 'dart:math';
import 'package:flutter/material.dart';
import '../../model/weather_model.dart';
import '../../utils/app_theme.dart';

class SkyBackground extends StatefulWidget {
  final CurrentWeather? weather;
  final Widget child;

  const SkyBackground({super.key, this.weather, required this.child});

  @override
  State<SkyBackground> createState() => _SkyBackgroundState();
}

class _SkyBackgroundState extends State<SkyBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.weather != null
        ? AppTheme.getWeatherColors(
            widget.weather!.weatherCode, widget.weather!.isDay)
        : [AppTheme.nightly, const Color(0xFF0D0D2B), AppTheme.background];

    final weatherCode = widget.weather?.weatherCode ?? 0;
    final isDay = widget.weather?.isDay ?? false;

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        fit: StackFit.expand,
        children: [
          // ── Gradient base ───────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.background,
                  Color.lerp(AppTheme.background, colors[2].withOpacity(0.25),
                      0.5 + sin(_ctrl.value * 2 * pi) * 0.1)!,
                  AppTheme.background,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // ── Nebula blobs ─────────────────────────────────────────────────
          CustomPaint(
            painter: _NebulaPainter(
              anim:    _ctrl.value,
              color:   colors[0],
              code:    weatherCode,
              isDay:   isDay,
            ),
          ),
          // ── Content ───────────────────────────────────────────────────────
          widget.child,
        ],
      ),
    );
  }
}

// ── Painter ───────────────────────────────────────────────────────────────────
class _NebulaPainter extends CustomPainter {
  final double anim;
  final Color  color;
  final int    code;
  final bool   isDay;

  const _NebulaPainter({
    required this.anim,
    required this.color,
    required this.code,
    required this.isDay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Pulsing accent blob top-right
    _blob(canvas, size,
      x: size.width * 0.85,
      y: size.height * 0.08,
      r: size.width * (0.55 + sin(anim * 2 * pi) * 0.04),
      opac: 0.06 + sin(anim * 2 * pi + 1) * 0.02,
    );
    // Slower blob bottom-left
    _blob(canvas, size,
      x: size.width * 0.15,
      y: size.height * 0.72,
      r: size.width * (0.48 + cos(anim * 2 * pi) * 0.035),
      opac: 0.05 + cos(anim * 2 * pi) * 0.018,
    );
    // Tiny accent blob mid-right
    _blob(canvas, size,
      x: size.width * 0.9,
      y: size.height * 0.45,
      r: size.width * 0.22,
      opac: 0.04,
    );

    // Rain/snow/storm particles
    if (_isRainy(code)) _drawRain(canvas, size);
    if (_isSnowy(code)) _drawSnow(canvas, size);
    if (!isDay)        _drawStars(canvas, size);
  }

  void _blob(Canvas canvas, Size size,
      {required double x, required double y, required double r, required double opac}) {
    canvas.drawCircle(
      Offset(x, y),
      r,
      Paint()
        ..shader = RadialGradient(colors: [
          color.withOpacity(opac * 1.8),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(center: Offset(x, y), radius: r))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 60),
    );
  }

  void _drawStars(Canvas canvas, Size size) {
    final rng = Random(55555);
    for (int i = 0; i < 60; i++) {
      final x    = rng.nextDouble() * size.width;
      final y    = rng.nextDouble() * size.height * 0.7;
      final r    = 0.5 + rng.nextDouble() * 1.0;
      final flicker = (sin(anim * 2 * pi * (0.5 + rng.nextDouble()) + i) + 1) / 2;
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = Colors.white.withOpacity(0.12 + flicker * 0.28),
      );
    }
  }

  void _drawRain(Canvas canvas, Size size) {
    final rng = Random(12312);
    final p   = Paint()
      ..color       = const Color(0xFF4FC3F7).withOpacity(0.18)
      ..strokeWidth = 1.0
      ..strokeCap   = StrokeCap.round;
    for (int i = 0; i < 30; i++) {
      final xBase = rng.nextDouble() * size.width;
      final yBase = rng.nextDouble() * size.height;
      final speed = 0.04 + rng.nextDouble() * 0.06;
      final y     = (yBase + anim / speed * 100) % size.height;
      final x     = xBase + sin(y * 0.03) * 3;
      canvas.drawLine(Offset(x, y), Offset(x - 3, y + 12), p);
    }
  }

  void _drawSnow(Canvas canvas, Size size) {
    final rng = Random(77777);
    for (int i = 0; i < 24; i++) {
      final xBase = rng.nextDouble() * size.width;
      final yBase = rng.nextDouble() * size.height;
      final speed = 0.015 + rng.nextDouble() * 0.025;
      final y     = (yBase + anim / speed * 40) % size.height;
      final x     = xBase + sin(anim * 2 * pi + i) * 8;
      canvas.drawCircle(
        Offset(x, y),
        2.5,
        Paint()..color = Colors.white.withOpacity(0.25),
      );
    }
  }

  bool _isRainy(int c) => (c >= 51 && c <= 67) || (c >= 80 && c <= 82);
  bool _isSnowy(int c) => (c >= 71 && c <= 77) || (c >= 85 && c <= 86);

  @override
  bool shouldRepaint(_NebulaPainter old) =>
      anim != old.anim || code != old.code;
}
