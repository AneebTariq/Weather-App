import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../model/weather_model.dart';
import '../../utils/app_theme.dart';

class StatsPanel extends StatelessWidget {
  final CurrentWeather weather;
  final Color accentColor;

  const StatsPanel({
    super.key,
    required this.weather,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final stats = [
      _Stat(
        label:   'WIND',
        value:   '${weather.windSpeed.round()}',
        unit:    'km/h',
        icon:    Icons.air_rounded,
        dial:    weather.windSpeed / 120.0,
        accent:  const Color(0xFF80DEEA),
      ),
      _Stat(
        label:   'HUMIDITY',
        value:   '${weather.humidity}',
        unit:    '%',
        icon:    Icons.water_drop_outlined,
        dial:    weather.humidity / 100.0,
        accent:  const Color(0xFF4FC3F7),
      ),
      _Stat(
        label:   'UV INDEX',
        value:   weather.uvIndex.toStringAsFixed(1),
        unit:    '',
        icon:    Icons.wb_sunny_outlined,
        dial:    (weather.uvIndex / 11.0).clamp(0.0, 1.0),
        accent:  const Color(0xFFFFB347),
      ),
      _Stat(
        label:   'PRECIP.',
        value:   weather.precipitation.toStringAsFixed(1),
        unit:    'mm',
        icon:    Icons.umbrella_outlined,
        dial:    (weather.precipitation / 20.0).clamp(0.0, 1.0),
        accent:  const Color(0xFF5C6BC0),
      ),
      _Stat(
        label:   'CLOUD',
        value:   '${weather.cloudCover}',
        unit:    '%',
        icon:    Icons.cloud_outlined,
        dial:    weather.cloudCover / 100.0,
        accent:  const Color(0xFF90A4AE),
      ),
      _Stat(
        label:   'DIRECTION',
        value:   _compass(weather.windDirection),
        unit:    '${weather.windDirection}°',
        icon:    Icons.explore_outlined,
        dial:    weather.windDirection / 360.0,
        accent:  accentColor,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Text(
            'ATMOSPHERE',
            style: GoogleFonts.rajdhani(
              color: AppTheme.textTertiary,
              fontSize: 11,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount:   2,
            crossAxisSpacing: 10,
            mainAxisSpacing:  10,
            childAspectRatio: 1.35,
          ),
          itemCount: stats.length,
          itemBuilder: (_, i) => _StatCard(stat: stats[i]),
        ),
      ],
    );
  }

  static String _compass(int deg) {
    const dirs = ['N','NE','E','SE','S','SW','W','NW'];
    return dirs[((deg + 22.5) % 360 ~/ 45)];
  }
}

// ── Data class ────────────────────────────────────────────────────────────────
class _Stat {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final double dial; // 0.0–1.0
  final Color accent;

  const _Stat({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.dial,
    required this.accent,
  });
}

// ── Single stat card ──────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final _Stat stat;
  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card.withOpacity(0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Label
              Text(
                stat.label,
                style: GoogleFonts.rajdhani(
                  color: AppTheme.textTertiary,
                  fontSize: 10,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // Arc dial
              SizedBox(
                width: 28,
                height: 28,
                child: CustomPaint(
                  painter: _ArcDialPainter(value: stat.dial, color: stat.accent),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Value
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                stat.value,
                style: GoogleFonts.orbitron(
                  fontSize: 22,
                  fontWeight: FontWeight.w300,
                  color: AppTheme.textPrimary,
                  height: 1,
                ),
              ),
              if (stat.unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    stat.unit,
                    style: GoogleFonts.exo2(
                      fontSize: 11,
                      color: AppTheme.textTertiary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          // Thin accent bar
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: stat.dial.clamp(0.0, 1.0),
              backgroundColor: AppTheme.border,
              valueColor: AlwaysStoppedAnimation<Color>(stat.accent.withOpacity(0.85)),
              minHeight: 2,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Arc dial painter ──────────────────────────────────────────────────────────
class _ArcDialPainter extends CustomPainter {
  final double value;
  final Color  color;
  const _ArcDialPainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final c    = Offset(size.width / 2, size.height / 2);
    final r    = size.width / 2 - 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawArc(rect, -pi * 0.75, pi * 1.5, false,
        Paint()
          ..style       = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap   = StrokeCap.round
          ..color       = AppTheme.border);

    if (value > 0) {
      canvas.drawArc(rect, -pi * 0.75, pi * 1.5 * value.clamp(0.0, 1.0), false,
          Paint()
            ..style       = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap   = StrokeCap.round
            ..color       = color);
    }
  }

  @override
  bool shouldRepaint(_ArcDialPainter _) => false;
}
