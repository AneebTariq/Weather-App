import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../model/weather_model.dart';
import '../../utils/app_theme.dart';

// ── Public widget ─────────────────────────────────────────────────────────────
class WeatherOrb extends StatefulWidget {
  final CurrentWeather weather;
  final double size;

  const WeatherOrb({
    super.key,
    required this.weather,
    this.size = 270.0,
  });

  @override
  State<WeatherOrb> createState() => _WeatherOrbState();
}

class _WeatherOrbState extends State<WeatherOrb> with TickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late AnimationController _orbitCtrl;
  late AnimationController _dustCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _orbitCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 9))
      ..repeat();
    _dustCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 22))
      ..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _orbitCtrl.dispose();
    _dustCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.getWeatherColors(
        widget.weather.weatherCode, widget.weather.isDay);

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseCtrl, _orbitCtrl, _dustCtrl]),
      builder: (_, __) => SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // ── Painted orb ──────────────────────────────────────────────
            CustomPaint(
              size: Size(widget.size, widget.size),
              painter: _OrbPainter(
                pulse:    CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut).value,
                orbit:    CurvedAnimation(parent: _orbitCtrl, curve: Curves.linear).value,
                dust:     CurvedAnimation(parent: _dustCtrl,  curve: Curves.linear).value,
                colors:   colors,
                humidity: widget.weather.humidity,
                windSpeed:    widget.weather.windSpeed,
                windDirection: widget.weather.windDirection,
              ),
            ),
            // ── Temperature overlay ───────────────────────────────────────
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.weather.temperature.round()}°',
                  style: GoogleFonts.orbitron(
                    fontSize: widget.size * 0.22,
                    fontWeight: FontWeight.w200,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'FEELS ${widget.weather.apparentTemperature.round()}°',
                  style: GoogleFonts.rajdhani(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.55),
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Custom painter ────────────────────────────────────────────────────────────
class _OrbPainter extends CustomPainter {
  final double pulse;
  final double orbit;
  final double dust;
  final List<Color> colors;
  final int    humidity;
  final double windSpeed;
  final int    windDirection;

  const _OrbPainter({
    required this.pulse,
    required this.orbit,
    required this.dust,
    required this.colors,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
  });

  Color get _primary => colors[0];

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.34;

    _drawAtmoGlow(canvas, c, r);
    _drawHumidityRing(canvas, c, r);
    _drawOrbitRing(canvas, c, r);
    _drawCoreSphere(canvas, c, r);
    _drawDustParticles(canvas, c, r);
    if (windSpeed > 0.5) _drawWindArrow(canvas, c, r);
  }

  // ── Atmospheric glow ──────────────────────────────────────────────────────
  void _drawAtmoGlow(Canvas canvas, Offset c, double r) {
    for (int i = 4; i >= 1; i--) {
      final gr   = r * (1.3 + i * 0.32 + pulse * 0.18);
      final opac = ((0.09 - i * 0.014) + pulse * 0.025).clamp(0.0, 0.25);
      canvas.drawCircle(
        c,
        gr,
        Paint()
          ..shader = RadialGradient(colors: [
            _primary.withOpacity(opac * 2.0),
            _primary.withOpacity(0.0),
          ]).createShader(Rect.fromCircle(center: c, radius: gr))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
    }
  }

  // ── Humidity progress ring ─────────────────────────────────────────────────
  void _drawHumidityRing(Canvas canvas, Offset c, double r) {
    final rr   = r * 1.22;
    final rect = Rect.fromCircle(center: c, radius: rr);
    const sw   = 2.8;

    // Track
    canvas.drawArc(
      rect, 0, 2 * pi, false,
      Paint()
        ..style       = PaintingStyle.stroke
        ..strokeWidth = sw
        ..color       = Colors.white.withOpacity(0.08),
    );

    // Fill
    if (humidity > 0) {
      final sweep = (humidity / 100) * 2 * pi;
      canvas.drawArc(
        rect, -pi / 2, sweep, false,
        Paint()
          ..style       = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap   = StrokeCap.round
          ..shader      = SweepGradient(
            startAngle: -pi / 2,
            endAngle:   -pi / 2 + sweep,
            colors: [
              const Color(0xFF4FC3F7).withOpacity(0.9),
              const Color(0xFF0288D1).withOpacity(0.9),
            ],
            transform: const GradientRotation(-pi / 2),
          ).createShader(rect),
      );
      // End dot
      final ea = -pi / 2 + sweep;
      canvas.drawCircle(
        Offset(c.dx + cos(ea) * rr, c.dy + sin(ea) * rr),
        3.8,
        Paint()..color = const Color(0xFF4FC3F7),
      );
    }
  }

  // ── Orbit ring (Saturn-style) ─────────────────────────────────────────────
  void _drawOrbitRing(Canvas canvas, Offset c, double r) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(orbit * 2 * pi);

    final ringRect = Rect.fromCenter(
      center: Offset.zero,
      width:  r * 2.65,
      height: r * 0.52,
    );

    canvas.drawOval(
      ringRect,
      Paint()
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader      = SweepGradient(colors: [
            _primary.withOpacity(0.85),
            _primary.withOpacity(0.04),
            _primary.withOpacity(0.85),
          ], stops: const [0.0, 0.5, 1.0]).createShader(ringRect),
    );

    // Moon dot travelling the ring
    final ma = orbit * 2 * pi;
    final mx = cos(ma) * r * 1.325;
    final my = sin(ma) * r * 0.26;
    canvas.drawCircle(Offset(mx, my), 3.5,
        Paint()..color = _primary..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawCircle(Offset(mx, my), 2.5,
        Paint()..color = Colors.white.withOpacity(0.92));

    canvas.restore();
  }

  // ── Core sphere with 3-D shading ──────────────────────────────────────────
  void _drawCoreSphere(Canvas canvas, Offset c, double r) {
    final rect = Rect.fromCircle(center: c, radius: r);

    // Base gradient
    canvas.drawCircle(c, r, Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        colors: [
          colors[0].withOpacity(0.95),
          colors.length > 1 ? colors[1] : colors[0],
          colors.length > 2 ? colors[2] : colors[0].withOpacity(0.5),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect));

    // Specular highlight (top-left)
    canvas.drawCircle(c, r, Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.38, -0.38),
        colors: [Colors.white.withOpacity(0.42), Colors.transparent],
        stops: const [0.0, 0.48],
      ).createShader(rect));

    // Rim shadow (bottom-right)
    canvas.drawCircle(c, r, Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.35, 0.42),
        colors: [Colors.black.withOpacity(0.48), Colors.transparent],
        stops: const [0.0, 0.65],
      ).createShader(rect));

    // Rim light reflection (lower edge)
    canvas.drawCircle(c, r, Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.62, 0.65),
        colors: [colors[0].withOpacity(0.28), Colors.transparent],
        stops: const [0.0, 0.35],
      ).createShader(rect));
  }

  // ── Orbital dust particles ────────────────────────────────────────────────
  void _drawDustParticles(Canvas canvas, Offset c, double r) {
    const count = 12;
    final rng   = Random(99999); // fixed seed → deterministic layout

    for (int i = 0; i < count; i++) {
      final baseAngle  = (i / count) * 2 * pi;
      final orbitR     = r * (1.42 + rng.nextDouble() * 0.55);
      final vScale     = 0.28 + rng.nextDouble() * 0.14;
      final speed      = 0.18 + rng.nextDouble() * 0.55;
      final sz         = 1.1 + rng.nextDouble() * 2.2;
      final opac       = 0.22 + rng.nextDouble() * 0.52;
      final yOff       = (rng.nextDouble() - 0.5) * r * 0.28;

      final angle = baseAngle + dust * 2 * pi * speed;
      final x     = c.dx + cos(angle) * orbitR;
      final y     = c.dy + sin(angle) * orbitR * vScale + yOff;

      canvas.drawCircle(Offset(x, y), sz,
          Paint()..color = _primary.withOpacity(opac));
    }
  }

  // ── Wind direction arrow ──────────────────────────────────────────────────
  void _drawWindArrow(Canvas canvas, Offset c, double r) {
    final ac     = Offset(c.dx + r * 0.52, c.dy + r * 0.48);
    final angle  = ((windDirection - 180) * pi / 180);
    const len    = 16.0;

    final start = Offset(ac.dx - cos(angle) * len / 2, ac.dy - sin(angle) * len / 2);
    final end   = Offset(ac.dx + cos(angle) * len / 2, ac.dy + sin(angle) * len / 2);

    final p = Paint()
      ..color      = Colors.white.withOpacity(0.55)
      ..strokeWidth = 1.5
      ..strokeCap  = StrokeCap.round;
    canvas.drawLine(start, end, p);

    final head = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(end.dx - cos(angle - 0.5) * 7, end.dy - sin(angle - 0.5) * 7)
      ..lineTo(end.dx - cos(angle + 0.5) * 7, end.dy - sin(angle + 0.5) * 7)
      ..close();
    canvas.drawPath(head, Paint()..color = Colors.white.withOpacity(0.55));
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      pulse != old.pulse || orbit != old.orbit || dust != old.dust;
}
