import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:bishkek_air/models/air_quality.dart';
import 'package:bishkek_air/models/sensor_station.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Сервис World Air Quality Index API.
/// Токен: https://aqicn.org/data-platform/token/
/// Передавайте при запуске: `--dart-define=WAQI_TOKEN=your_token`
class WaqiService {
  WaqiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _baseUrl = 'https://api.waqi.info';
  static const _envToken =
      String.fromEnvironment('WAQI_TOKEN', defaultValue: '');

  static String get token => _envToken;

  bool get hasToken => token.isNotEmpty;

  /// Поиск станции по координатам.
  Future<AirQuality> fetchByGeo(double lat, double lng) async {
    if (!hasToken) return AirQuality.demo();
    final uri = Uri.parse('$_baseUrl/feed/geo:$lat;$lng/?token=$token');
    return _fetch(uri);
  }

  /// Поиск по названию города / станции.
  Future<AirQuality> fetchByCity(String city) async {
    if (!hasToken) return AirQuality.demo(city: city);
    final encoded = Uri.encodeComponent(city);
    final uri = Uri.parse('$_baseUrl/feed/$encoded/?token=$token');
    return _fetch(uri);
  }

  /// Загружает станции WAQI внутри прямоугольника карты.
  /// Формат WAQI map API: /map/bounds/?latlng=lat1,lng1,lat2,lng2&token=...
  Future<List<SensorStation>> fetchStationsByBounds({
    required double latMin,
    required double lngMin,
    required double latMax,
    required double lngMax,
  }) async {
    if (!hasToken) return const [];
    final uri = Uri.parse(
      '$_baseUrl/map/bounds/?latlng=$latMin,$lngMin,$latMax,$lngMax&token=$token',
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw WaqiException('HTTP ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['status'] != 'ok') {
      throw WaqiException(body['data']?.toString() ?? 'Ошибка WAQI map API');
    }

    final list = (body['data'] as List<dynamic>? ?? const []);
    return list.map((raw) {
      final item = raw as Map<String, dynamic>;
      final station = item['station'] as Map<String, dynamic>? ?? const {};
      final aqiRaw = item['aqi'];

      int parseAqi(dynamic v) {
        if (v is num) return v.toInt();
        if (v is String) return int.tryParse(v) ?? 0;
        return 0;
      }

      final lat = (item['lat'] as num?)?.toDouble() ?? 0.0;
      final lng = (item['lon'] as num?)?.toDouble() ?? 0.0;
      final aqi = parseAqi(aqiRaw).clamp(0, 500);

      return SensorStation(
        id: 'waqi-${item['uid'] ?? '$lat-$lng'}',
        name: (station['name'] as String?)?.trim().isNotEmpty == true
            ? station['name'] as String
            : 'WAQI station',
        position: LatLng(lat, lng),
        aqi: aqi,
        // В map/bounds обычно нет PM, поэтому используем аппроксимацию.
        pm25: _pm25ApproxFromAqi(aqi),
        pm10: _pm10ApproxFromAqi(aqi),
        source: SensorSource.estimate,
      );
    }).toList();
  }

  double _pm25ApproxFromAqi(int aqi) => (aqi * 0.45).clamp(0, 500).toDouble();
  double _pm10ApproxFromAqi(int aqi) => (aqi * 0.70).clamp(0, 500).toDouble();

  Future<AirQuality> _fetch(Uri uri) async {
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw WaqiException('HTTP ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['status'] != 'ok') {
      throw WaqiException(body['data']?.toString() ?? 'Ошибка WAQI API');
    }
    return AirQuality.fromJson(body);
  }

  void dispose() => _client.close();
}

class WaqiException implements Exception {
  WaqiException(this.message);
  final String message;
  @override
  String toString() => 'WaqiException: $message';
}
