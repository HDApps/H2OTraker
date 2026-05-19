import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherData {
  final double temperatureCelsius;
  final int weatherCode;
  final String city;
  final double feelsLike;

  const WeatherData({
    required this.temperatureCelsius,
    required this.weatherCode,
    required this.city,
    this.feelsLike = 0,
  });

  String get emoji {
    if (weatherCode == 0) return '☀️';
    if (weatherCode <= 3) return '⛅';
    if (weatherCode <= 49) return '🌫️';
    if (weatherCode <= 69) return '🌧️';
    if (weatherCode <= 79) return '❄️';
    if (weatherCode <= 99) return '⛈️';
    return '🌤️';
  }

  String get description {
    if (weatherCode == 0) return 'Clear Sky';
    if (weatherCode <= 3) return 'Partly Cloudy';
    if (weatherCode <= 49) return 'Foggy';
    if (weatherCode <= 67) return 'Rainy';
    if (weatherCode <= 77) return 'Snowy';
    if (weatherCode <= 99) return 'Thunderstorm';
    return 'Variable';
  }

  String get hydrationTip {
    if (temperatureCelsius >= 35) return 'Extreme heat! Drink +750ml extra today 🌡️';
    if (temperatureCelsius >= 30) return 'Hot weather! Add +500ml to your goal ☀️';
    if (temperatureCelsius >= 25) return 'Warm day — stay well hydrated! 💧';
    if (temperatureCelsius >= 15) return 'Great weather to hit your goal today! 🎯';
    return 'Cold outside — indoor heating dehydrates too! 🧊';
  }
}

class WeatherService {
  static const String _geoUrl = 'http://ip-api.com/json/?fields=lat,lon,city';

  Future<WeatherData?> fetchWeather() async {
    try {
      // Step 1 — Get rough lat/lon from IP (no key needed)
      final geoResp = await http
          .get(Uri.parse(_geoUrl))
          .timeout(const Duration(seconds: 5));
      if (geoResp.statusCode != 200) return null;

      final geo = jsonDecode(geoResp.body) as Map<String, dynamic>;
      final double lat = (geo['lat'] as num?)?.toDouble() ?? 28.6;
      final double lon = (geo['lon'] as num?)?.toDouble() ?? 77.2;
      final String city = geo['city'] as String? ?? 'Your City';

      // Step 2 — Get weather from Open-Meteo (completely free, no key)
      final weatherUrl =
          'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon'
          '&current_weather=true&temperature_unit=celsius';

      final weatherResp = await http
          .get(Uri.parse(weatherUrl))
          .timeout(const Duration(seconds: 8));
      if (weatherResp.statusCode != 200) return null;

      final weather = jsonDecode(weatherResp.body) as Map<String, dynamic>;
      final current = weather['current_weather'] as Map<String, dynamic>;
      final temp = (current['temperature'] as num).toDouble();
      final code = (current['weathercode'] as num).toInt();

      return WeatherData(
        temperatureCelsius: temp,
        weatherCode: code,
        city: city,
      );
    } catch (_) {
      return null;
    }
  }
}
