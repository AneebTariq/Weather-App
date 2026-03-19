class WeatherData {
  final double latitude;
  final double longitude;
  final String timezone;
  final CurrentWeather current;
  final List<HourlyForecast> hourly;
  final List<DailyForecast> daily;

  const WeatherData({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.current,
    required this.hourly,
    required this.daily,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final c = json['current'] as Map<String, dynamic>;
    final h = json['hourly']  as Map<String, dynamic>;
    final d = json['daily']   as Map<String, dynamic>;

    // Hourly – first 24 slots
    final hTimes    = h['time']                       as List;
    final hTemps    = h['temperature_2m']             as List;
    final hPrecip   = h['precipitation_probability']  as List;
    final hCodes    = h['weather_code']               as List;

    final hourly = <HourlyForecast>[];
    for (int i = 0; i < hTimes.length && i < 24; i++) {
      hourly.add(HourlyForecast(
        time:              DateTime.parse(hTimes[i] as String),
        temperature:       (hTemps[i]  as num).toDouble(),
        precipProbability: (hPrecip[i] as num? ?? 0).toInt(),
        weatherCode:       (hCodes[i]  as num).toInt(),
      ));
    }

    // Daily – 7 days
    final dTimes    = d['time']                           as List;
    final dMax      = d['temperature_2m_max']             as List;
    final dMin      = d['temperature_2m_min']             as List;
    final dCodes    = d['weather_code']                   as List;
    final dPrecip   = d['precipitation_probability_max']  as List;
    final dSunrise  = d['sunrise']                        as List;
    final dSunset   = d['sunset']                         as List;

    final daily = <DailyForecast>[];
    for (int i = 0; i < dTimes.length; i++) {
      daily.add(DailyForecast(
        date:              DateTime.parse(dTimes[i]   as String),
        maxTemp:           (dMax[i]    as num).toDouble(),
        minTemp:           (dMin[i]    as num).toDouble(),
        weatherCode:       (dCodes[i]  as num).toInt(),
        precipProbability: (dPrecip[i] as num? ?? 0).toInt(),
        sunrise:           DateTime.parse(dSunrise[i] as String),
        sunset:            DateTime.parse(dSunset[i]  as String),
      ));
    }

    return WeatherData(
      latitude:  (json['latitude']  as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timezone:  json['timezone']   as String,
      current:   CurrentWeather.fromJson(c),
      hourly:    hourly,
      daily:     daily,
    );
  }
}

class CurrentWeather {
  final double temperature;
  final double apparentTemperature;
  final int    humidity;
  final double windSpeed;
  final int    windDirection;
  final double precipitation;
  final int    weatherCode;
  final int    cloudCover;
  final bool   isDay;
  final double uvIndex;

  const CurrentWeather({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.windSpeed,
    required this.windDirection,
    required this.precipitation,
    required this.weatherCode,
    required this.cloudCover,
    required this.isDay,
    required this.uvIndex,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> j) => CurrentWeather(
    temperature:          (j['temperature_2m']        as num).toDouble(),
    apparentTemperature:  (j['apparent_temperature']  as num).toDouble(),
    humidity:             (j['relative_humidity_2m']  as num).toInt(),
    windSpeed:            (j['wind_speed_10m']        as num).toDouble(),
    windDirection:        (j['wind_direction_10m']    as num).toInt(),
    precipitation:        (j['precipitation']         as num? ?? 0).toDouble(),
    weatherCode:          (j['weather_code']          as num).toInt(),
    cloudCover:           (j['cloud_cover']           as num? ?? 0).toInt(),
    isDay:                (j['is_day']                as num) == 1,
    uvIndex:              (j['uv_index']              as num? ?? 0).toDouble(),
  );
}

class HourlyForecast {
  final DateTime time;
  final double   temperature;
  final int      precipProbability;
  final int      weatherCode;

  const HourlyForecast({
    required this.time,
    required this.temperature,
    required this.precipProbability,
    required this.weatherCode,
  });
}

class DailyForecast {
  final DateTime date;
  final double   maxTemp;
  final double   minTemp;
  final int      weatherCode;
  final int      precipProbability;
  final DateTime sunrise;
  final DateTime sunset;

  const DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    required this.precipProbability,
    required this.sunrise,
    required this.sunset,
  });
}

class LocationResult {
  final String name;
  final String country;
  final String? admin1;
  final double latitude;
  final double longitude;

  const LocationResult({
    required this.name,
    required this.country,
    this.admin1,
    required this.latitude,
    required this.longitude,
  });

  factory LocationResult.fromJson(Map<String, dynamic> j) => LocationResult(
    name:      j['name']      as String,
    country:   j['country']   as String? ?? '',
    admin1:    j['admin1']    as String?,
    latitude:  (j['latitude']  as num).toDouble(),
    longitude: (j['longitude'] as num).toDouble(),
  );

  String get displayName =>
      admin1 != null ? '$name, $admin1, $country' : '$name, $country';
}
