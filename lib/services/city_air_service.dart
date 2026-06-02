import 'dart:math' as math;

import 'package:bishkek_air/models/air_quality.dart';
import 'package:bishkek_air/models/location_city.dart';
import 'package:bishkek_air/models/sensor_station.dart';
import 'package:bishkek_air/services/waqi_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Средние показатели качества воздуха по всем датчикам в зоне города.
class CityAirService {
  CityAirService({WaqiService? waqi}) : _waqi = waqi ?? WaqiService();

  final WaqiService _waqi;

  static const _boundsDelta = 0.16;
  static const _maxDistanceKm = 28.0;

  Future<AirQuality> fetchAverageForCity(LocationCity city) async {
    if (!_waqi.hasToken) {
      return AirQuality.demo(city: city.name);
    }

    final stations = await _collectStations(center: LatLng(city.lat, city.lng));

    if (stations.isNotEmpty) {
      return AirQuality.fromStations(
        stations: stations,
        city: city.name,
      );
    }

    // Запасной вариант: одна станция по имени города.
    try {
      final single = await _waqi.fetchByCity(city.name);
      return AirQuality(
        aqi: single.aqi,
        pm25: single.pm25,
        pm10: single.pm10,
        no2: single.no2,
        so2: single.so2,
        temperature: single.temperature,
        humidity: single.humidity,
        city: city.name,
        isCityAverage: true,
        stationCount: 1,
        updatedAt: single.updatedAt ?? DateTime.now(),
      );
    } catch (_) {
      return AirQuality.demo(city: city.name);
    }
  }

  /// Среднее по датчикам вокруг координат (режим геолокации).
  Future<AirQuality> fetchAverageNear({
    required double lat,
    required double lng,
    required String cityLabel,
  }) async {
    if (!_waqi.hasToken) {
      return AirQuality.demo(city: cityLabel);
    }

    final stations = await _collectStations(
      center: LatLng(lat, lng),
      boundsDelta: 0.12,
      maxDistanceKm: 18,
    );

    if (stations.isNotEmpty) {
      return AirQuality.fromStations(
        stations: stations,
        city: cityLabel,
      );
    }

    try {
      final single = await _waqi.fetchByGeo(lat, lng);
      return AirQuality(
        aqi: single.aqi,
        pm25: single.pm25,
        pm10: single.pm10,
        no2: single.no2,
        so2: single.so2,
        temperature: single.temperature,
        humidity: single.humidity,
        city: cityLabel,
        isCityAverage: true,
        stationCount: 1,
        updatedAt: single.updatedAt ?? DateTime.now(),
      );
    } catch (_) {
      return AirQuality.demo(city: cityLabel);
    }
  }

  Future<List<SensorStation>> _collectStations({
    required LatLng center,
    double boundsDelta = _boundsDelta,
    double maxDistanceKm = _maxDistanceKm,
  }) async {
    final latMin = center.latitude - boundsDelta;
    final lngMin = center.longitude - boundsDelta;
    final latMax = center.latitude + boundsDelta;
    final lngMax = center.longitude + boundsDelta;

    final waqiStations = await _waqi.fetchStationsByBounds(
      latMin: latMin,
      lngMin: lngMin,
      latMax: latMax,
      lngMax: lngMax,
    );

    final merged = <String, SensorStation>{};
    for (final s in waqiStations) {
      if (_distanceKm(center, s.position) <= maxDistanceKm && s.aqi > 0) {
        merged[s.id] = s;
      }
    }

    return merged.values.toList();
  }

  static double _distanceKm(LatLng a, LatLng b) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRad(b.latitude - a.latitude);
    final dLng = _toRad(b.longitude - a.longitude);
    final lat1 = _toRad(a.latitude);
    final lat2 = _toRad(b.latitude);
    final h = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * earthRadiusKm * math.asin(math.sqrt(h));
  }

  static double _toRad(double deg) => deg * math.pi / 180;
}
