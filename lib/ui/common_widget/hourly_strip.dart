import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../model/weather_model.dart';
import '../../utils/app_theme.dart';
import 'dart:ui' as ui;
class HourlyStrip extends StatefulWidget {
  final List<HourlyForecast> hourly;
  final Color accentColor;

  const HourlyStrip({
    super.key,
    required this.hourly,
    required this.accentColor,
  });

  @override
  State<HourlyStrip> createState() => _HourlyStripState();
}

class _HourlyStripState extends State<HourlyStrip>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _reveal;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..forward();
    _reveal = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final hours = widget.hourly.take(24).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
          child: Text(
            'HOURLY FORECAST',
            style: GoogleFonts.rajdhani(
              color: AppTheme.textTertiary,
              fontSize: 11,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        // ── Waveform ─────────────────────────────────────────────────────
        SizedBox(
          height: 140,
          child: AnimatedBuilder(
            animation: _reveal,
            builder: (_, __) => CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 140),
              painter: _WaveformPainter(
                hours:   hours,
                accent:  widget.accentColor,
                reveal:  _reveal.value,
              ),
            ),
          ),
        ),
        // ── Hour labels ──────────────────────────────────────────────────
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            itemCount: hours.length,
            itemBuilder: (_, i) {
              final isNow = i == 0;
              return SizedBox(
                width: 56,
                child: Center(
                  child: Text(
                    isNow ? 'NOW' : DateFormat('ha').format(hours[i].time),
                    style: GoogleFonts.rajdhani(
                      fontSize: 11,
                      color: isNow
                          ? widget.accentColor
                          : AppTheme.textTertiary,
                      letterSpacing: 1.2,
                      fontWeight: isNow ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Waveform CustomPainter ────────────────────────────────────────────────────
class _WaveformPainter extends CustomPainter {
  final List<HourlyForecast> hours;
  final Color  accent;
  final double reveal;

  const _WaveformPainter({
    required this.hours,
    required this.accent,
    required this.reveal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (hours.isEmpty) return;

    final temps    = hours.map((h) => h.temperature).toList();
    final minT     = temps.reduce(min);
    final maxT     = temps.reduce(max);
    final range    = (maxT - minT).abs().clamp(1.0, double.infinity);
    const padLeft  = 28.0;
    const padRight = 28.0;
    final w        = size.width - padLeft - padRight;
    const padTop   = 20.0;
    const padBot   = 24.0;
    final h        = size.height - padTop - padBot;
    final step     = w / (hours.length - 1).clamp(1, hours.length);

    Offset pt(int i) {
      final x = padLeft + i * step;
      final y = padTop + (1.0 - (temps[i] - minT) / range) * h;
      return Offset(x, y);
    }

    // Limit path to revealed portion
    final revealX = padLeft + reveal * w;

    // ── Fill under curve ──────────────────────────────────────────────────
    final fill = Path();
    fill.moveTo(padLeft, padTop + h);
    for (int i = 0; i < hours.length; i++) {
      final p = pt(i);
      if (p.dx > revealX) break;
      if (i == 0) {
        fill.lineTo(p.dx, p.dy);
      } else {
        final prev = pt(i - 1);
        final cp1  = Offset(prev.dx + step * 0.4, prev.dy);
        final cp2  = Offset(p.dx  - step * 0.4, p.dy);
        fill.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p.dx, p.dy);
      }
    }
    fill.lineTo(revealX.clamp(padLeft, padLeft + w), padTop + h);
    fill.close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end:   Alignment.bottomCenter,
          colors: [
            accent.withOpacity(0.22),
            accent.withOpacity(0.02),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.fill,
    );

    // ── Curve stroke ─────────────────────────────────────────────────────
    final line = Path();
    for (int i = 0; i < hours.length; i++) {
      final p = pt(i);
      if (p.dx > revealX + 1) break;
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        final prev = pt(i - 1);
        final cp1  = Offset(prev.dx + step * 0.4, prev.dy);
        final cp2  = Offset(p.dx  - step * 0.4, p.dy);
        line.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, p.dx, p.dy);
      }
    }

    canvas.drawPath(
      line,
      Paint()
        ..style       = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap   = StrokeCap.round
        ..strokeJoin  = StrokeJoin.round
        ..shader      = LinearGradient(
          colors: [accent.withOpacity(0.9), accent.withOpacity(0.5)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    // ── Dots + temp labels at every 3rd hour ──────────────────────────────
    final textPainter = TextPainter(textDirection: ui.TextDirection.ltr);
    for (int i = 0; i < hours.length; i += 3) {
      final p = pt(i);
      if (p.dx > revealX) break;

      canvas.drawCircle(p, 3.5, Paint()..color = accent);
      canvas.drawCircle(p, 2.0, Paint()..color = Colors.white.withOpacity(0.9));

      textPainter.text = TextSpan(
        text: '${temps[i].round()}°',
        style: GoogleFonts.rajdhani(
          fontSize: 11,
          color: Colors.white.withOpacity(0.7),
          fontWeight: FontWeight.w600,
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(p.dx - textPainter.width / 2, p.dy - 20),
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => reveal != old.reveal;
}
