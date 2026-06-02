import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:bishkek_air/models/weather.dart';

/// Бесплатный прогноз без API-ключа: https://open-meteo.com/
class OpenMeteoService {
  OpenMeteoService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherData> fetchCurrent({
    required double lat,
    required double lng,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': lat.toString(),
        'longitude': lng.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,weather_code,is_day,wind_speed_10m,apparent_temperature',
        'timezone': 'auto',
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw OpenMeteoException('HTTP ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['current'] == null) {
      throw OpenMeteoException('Нет данных о текущей погоде');
    }
    return WeatherData.fromOpenMeteoJson(body);
  }

  void dispose() => _client.close();
}

class OpenMeteoException implements Exception {
  OpenMeteoException(this.message);
  final String message;
  @override
  String toString() => 'OpenMeteoException: $message';
}
