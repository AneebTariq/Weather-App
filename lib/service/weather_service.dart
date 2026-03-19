import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/weather_model.dart';

class WeatherService {
  WeatherService._();
  static final WeatherService instance = WeatherService._();

  static const String _baseWeather  = 'https://api.open-meteo.com/v1/forecast';
  static const String _baseGeocode  = 'https://geocoding-api.open-meteo.com/v1/search';

  // ── Fetch full weather data ───────────────────────────────────────────────
  Future<WeatherData> getWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_baseWeather).replace(queryParameters: {
      'latitude':  latitude.toString(),
      'longitude': longitude.toString(),
      'current': [
        'temperature_2m',
        'relative_humidity_2m',
        'apparent_temperature',
        'is_day',
        'precipitation',
        'weather_code',
        'cloud_cover',
        'wind_speed_10m',
        'wind_direction_10m',
        'uv_index',
      ].join(','),
      'hourly': [
        'temperature_2m',
        'precipitation_probability',
        'weather_code',
      ].join(','),
      'daily': [
        'weather_code',
        'temperature_2m_max',
        'temperature_2m_min',
        'precipitation_probability_max',
        'sunrise',
        'sunset',
      ].join(','),
      'timezone':     'auto',
      'forecast_days': '7',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw WeatherServiceException(
          'Server error ${response.statusCode}: ${response.reasonPhrase}');
    }

    try {
      return WeatherData.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>);
    } catch (e) {
      throw WeatherServiceException('Failed to parse weather data: $e');
    }
  }

  // ── Search locations ──────────────────────────────────────────────────────
  Future<List<LocationResult>> searchLocations(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse(_baseGeocode).replace(queryParameters: {
      'name':     query.trim(),
      'count':    '8',
      'language': 'en',
      'format':   'json',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) return [];

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List?;
    if (results == null) return [];

    return results
        .whereType<Map<String, dynamic>>()
        .map(LocationResult.fromJson)
        .toList();
  }
}

class WeatherServiceException implements Exception {
  final String message;
  const WeatherServiceException(this.message);
  @override
  String toString() => 'WeatherServiceException: $message';
}
