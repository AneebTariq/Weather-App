import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ── Core palette ──────────────────────────────────────────────────────────
  static const Color background  = Color(0xFF04060F);
  static const Color surface     = Color(0xFF0D1117);
  static const Color card        = Color(0xFF111827);
  static const Color border      = Color(0xFF1F2937);
  static const Color textPrimary = Color(0xFFE5E7EB);
  static const Color textSecondary = Color(0xFF9CA3AF);
  static const Color textTertiary  = Color(0xFF4B5563);

  // ── Weather accent colours ────────────────────────────────────────────────
  static const Color sunny   = Color(0xFFFFB347);
  static const Color rainy   = Color(0xFF4FC3F7);
  static const Color cloudy  = Color(0xFF90A4AE);
  static const Color snowy   = Color(0xFFB2EBF2);
  static const Color stormy  = Color(0xFF7C3AED);
  static const Color foggy   = Color(0xFF78909C);
  static const Color nightly = Color(0xFF3F51B5);

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      surface: surface,
      primary: sunny,
    ),
    textTheme: GoogleFonts.exo2TextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.orbitron(
          color: textPrimary, fontWeight: FontWeight.w300),
      displayMedium: GoogleFonts.orbitron(
          color: textPrimary, fontWeight: FontWeight.w300),
      titleLarge: GoogleFonts.exo2(
          color: textPrimary, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      bodyMedium: GoogleFonts.exo2(color: textSecondary),
      labelSmall: GoogleFonts.rajdhani(
          color: textTertiary, letterSpacing: 1.8, fontWeight: FontWeight.w600),
    ),
  );

  // ── Weather gradient colours (3-stop) ─────────────────────────────────────
  static List<Color> getWeatherColors(int code, bool isDay) {
    if (!isDay) {
      return [nightly, const Color(0xFF1A237E), const Color(0xFF0D0D2B)];
    }
    if (code == 0) {
      return [const Color(0xFFFFE066), sunny, const Color(0xFFFF6B35)];
    } else if (code <= 3) {
      return [const Color(0xFF64B5F6), const Color(0xFF42A5F5), const Color(0xFF1565C0)];
    } else if (code <= 48) {
      return [foggy, const Color(0xFF607D8B), const Color(0xFF37474F)];
    } else if (code <= 67) {
      return [rainy, const Color(0xFF0288D1), const Color(0xFF01579B)];
    } else if (code <= 77) {
      return [snowy, const Color(0xFF80DEEA), const Color(0xFF26C6DA)];
    } else if (code <= 82) {
      return [rainy, const Color(0xFF039BE5), const Color(0xFF0277BD)];
    } else if (code <= 86) {
      return [snowy, const Color(0xFF80CBC4), const Color(0xFF26A69A)];
    } else {
      return [stormy, const Color(0xFF5C6BC0), const Color(0xFF283593)];
    }
  }

  static Color getWeatherAccent(int code, bool isDay) =>
      getWeatherColors(code, isDay).first;

  static String getWeatherDescription(int code, bool isDay) {
    switch (code) {
      case 0:  return isDay ? 'Clear Sky' : 'Clear Night';
      case 1:  return 'Mainly Clear';
      case 2:  return 'Partly Cloudy';
      case 3:  return 'Overcast';
      case 45: return 'Foggy';
      case 48: return 'Icy Fog';
      case 51: return 'Light Drizzle';
      case 53: return 'Moderate Drizzle';
      case 55: return 'Dense Drizzle';
      case 61: return 'Light Rain';
      case 63: return 'Moderate Rain';
      case 65: return 'Heavy Rain';
      case 71: return 'Light Snow';
      case 73: return 'Moderate Snow';
      case 75: return 'Heavy Snow';
      case 77: return 'Snow Grains';
      case 80: return 'Light Showers';
      case 81: return 'Moderate Showers';
      case 82: return 'Heavy Showers';
      case 85: return 'Snow Showers';
      case 86: return 'Heavy Snow Showers';
      case 95: return 'Thunderstorm';
      case 96: return 'Storm & Hail';
      case 99: return 'Severe Thunderstorm';
      default: return 'Unknown';
    }
  }

  static String getWeatherEmoji(int code, bool isDay) {
    switch (code) {
      case 0:              return isDay ? '☀' : '☽';
      case 1:              return '⛅';
      case 2:              return '⛅';
      case 3:              return '☁';
      case 45: case 48:    return '≋';
      case 51: case 53: case 55: return '🌦';
      case 61: case 63: case 65: return '🌧';
      case 71: case 73: case 75: return '❄';
      case 80: case 81: case 82: return '🌧';
      case 95: case 96: case 99: return '⛈';
      default:             return '◉';
    }
  }
}
