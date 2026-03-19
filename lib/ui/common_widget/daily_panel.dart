import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../model/weather_model.dart';
import '../../utils/app_theme.dart';

class DailyPanel extends StatelessWidget {
  final List<DailyForecast> daily;
  final Color accentColor;

  const DailyPanel({
    super.key,
    required this.daily,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
          child: Text(
            '7-DAY FORECAST',
            style: GoogleFonts.rajdhani(
              color: AppTheme.textTertiary,
              fontSize: 11,
              letterSpacing: 2.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.card.withOpacity(0.7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border, width: 0.5),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              children: [
                for (int i = 0; i < daily.length; i++) ...[
                  _DayTile(
                    day:         daily[i],
                    accentColor: accentColor,
                    isToday:     i == 0,
                    allMin:      daily.map((d) => d.minTemp).reduce(
                                   (a, b) => a < b ? a : b),
                    allMax:      daily.map((d) => d.maxTemp).reduce(
                                   (a, b) => a > b ? a : b),
                  ),
                  if (i < daily.length - 1)
                    Divider(
                      height: 0,
                      thickness: 0.4,
                      color: AppTheme.border,
                      indent: 20,
                      endIndent: 20,
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  final DailyForecast day;
  final Color accentColor;
  final bool isToday;
  final double allMin;
  final double allMax;

  const _DayTile({
    required this.day,
    required this.accentColor,
    required this.isToday,
    required this.allMin,
    required this.allMax,
  });

  @override
  Widget build(BuildContext context) {
    final range   = (allMax - allMin).clamp(1.0, double.infinity);
    final barStart = (day.minTemp - allMin) / range;
    final barEnd   = (day.maxTemp - allMin) / range;
    final emoji    = AppTheme.getWeatherEmoji(day.weatherCode, true);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          // Day name
          SizedBox(
            width: 52,
            child: Text(
              isToday ? 'TODAY' : DateFormat('EEE').format(day.date).toUpperCase(),
              style: GoogleFonts.rajdhani(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isToday ? accentColor : AppTheme.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
          ),

          // Weather emoji
          SizedBox(
            width: 28,
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),

          // Precip probability
          SizedBox(
            width: 36,
            child: day.precipProbability > 10
                ? Text(
                    '${day.precipProbability}%',
                    style: GoogleFonts.rajdhani(
                      fontSize: 11,
                      color: const Color(0xFF4FC3F7).withOpacity(0.8),
                      letterSpacing: 0.5,
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          const Spacer(),

          // Min temp
          Text(
            '${day.minTemp.round()}°',
            style: GoogleFonts.exo2(
              fontSize: 13,
              color: AppTheme.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),

          // Temp range bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SizedBox(
              width: 80,
              height: 4,
              child: CustomPaint(
                painter: _RangeBarPainter(
                  start:  barStart,
                  end:    barEnd,
                  accent: accentColor,
                ),
              ),
            ),
          ),

          // Max temp
          Text(
            '${day.maxTemp.round()}°',
            style: GoogleFonts.exo2(
              fontSize: 13,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeBarPainter extends CustomPainter {
  final double start;
  final double end;
  final Color accent;

  const _RangeBarPainter(
      {required this.start, required this.end, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    // Track
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(2),
      ),
      Paint()..color = AppTheme.border,
    );
    // Fill
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          start * size.width,
          0,
          (end - start) * size.width,
          size.height,
        ),
        const Radius.circular(2),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: [accent.withOpacity(0.6), accent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );
  }

  @override
  bool shouldRepaint(_RangeBarPainter _) => false;
}
