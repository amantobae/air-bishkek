import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:bishkek_air/models/sensor_station.dart';

/// Интерполяция значений между датчиками на регулярной сетке.
///
/// Это приближённая оценка для визуализации по всему городу:
/// - берём значения AQI/PM2.5/PM10 с ближайших датчиков
/// - сглаживаем обратно пропорционально расстоянию (IDW)
class PollutionInterpolationService {
  /// Радиус оценки (км) вокруг центра города.
  final double radiusKm;

  /// Параметр IDW: чем больше, тем сильнее "вес" ближайших точек.
  final double power;

  PollutionInterpolationService({
    this.radiusKm = 15,
    this.power = 2,
  });

  List<SensorStation> buildGridEstimates({
    required List<SensorStation> stations,
    required LatLng center,
    required int gridN,
  }) {
    if (stations.isEmpty) return const [];

    final metersRadius = radiusKm * 1000.0;
    final latRadiusDeg = metersRadius / 111320.0;
    final lngRadiusDeg =
        metersRadius / (111320.0 * cos(center.latitude * pi / 180.0));

    final latMin = center.latitude - latRadiusDeg;
    final latMax = center.latitude + latRadiusDeg;
    final lngMin = center.longitude - lngRadiusDeg;
    final lngMax = center.longitude + lngRadiusDeg;

    final stepLat = (latMax - latMin) / gridN;
    final stepLng = (lngMax - lngMin) / gridN;

    final estimates = <SensorStation>[];
    for (var i = 0; i <= gridN; i++) {
      for (var j = 0; j <= gridN; j++) {
        final lat = latMin + i * stepLat;
        final lng = lngMin + j * stepLng;
        final p = LatLng(lat, lng);

        final interpolated = _interpolateAtPoint(stations: stations, p: p);

        estimates.add(
          SensorStation(
            id: 'estimate-$i-$j',
            name: 'Оценка',
            position: p,
            aqi: interpolated.aqi,
            pm25: interpolated.pm25,
            pm10: interpolated.pm10,
            no2: interpolated.no2,
            so2: interpolated.so2,
            source: SensorSource.estimate,
          ),
        );
      }
    }

    return estimates;
  }

  _Interpolated _interpolateAtPoint({
    required List<SensorStation> stations,
    required LatLng p,
  }) {
    // IDW: w = 1 / (d^power + eps)
    const eps = 1e-6;

    double wSum = 0.0;
    double pm25Sum = 0.0;
    double pm10Sum = 0.0;
    double aqiSum = 0.0;

    double? no2Sum;
    double? no2WSum;
    double? so2Sum;
    double? so2WSum;

    for (final s in stations) {
      final d = _distanceMeters(p, s.position);
      final w = 1.0 / (pow(d, power) + eps);

      wSum += w;
      pm25Sum += w * s.pm25;
      pm10Sum += w * s.pm10;
      aqiSum += w * s.aqi;

      if (s.no2 != null) {
        final no2 = s.no2;
        no2Sum = (no2Sum ?? 0.0) + w * no2!;
        no2WSum = (no2WSum ?? 0.0) + w;
      }

      if (s.so2 != null) {
        final so2 = s.so2;
        so2Sum = (so2Sum ?? 0.0) + w * so2!;
        so2WSum = (so2WSum ?? 0.0) + w;
      }
    }

    final pm25 = pm25Sum / wSum;
    final pm10 = pm10Sum / wSum;
    final aqi = (aqiSum / wSum).round().clamp(0, 500);

    double? no2;
    if (no2Sum != null && no2WSum != null && no2WSum > 0) {
      no2 = no2Sum / no2WSum;
    }

    double? so2;
    if (so2Sum != null && so2WSum != null && so2WSum > 0) {
      so2 = so2Sum / so2WSum;
    }

    return _Interpolated(aqi: aqi, pm25: pm25, pm10: pm10, no2: no2, so2: so2);
  }

  /// Haversine distance (meters).
  double _distanceMeters(LatLng a, LatLng b) {
    const earthRadius = 6371000.0;

    final dLat = (b.latitude - a.latitude) * pi / 180.0;
    final dLng = (b.longitude - a.longitude) * pi / 180.0;

    final la1 = a.latitude * pi / 180.0;
    final la2 = b.latitude * pi / 180.0;

    final sinDLat = sin(dLat / 2);
    final sinDLng = sin(dLng / 2);

    final h = sinDLat * sinDLat + cos(la1) * cos(la2) * sinDLng * sinDLng;
    return 2 * earthRadius * asin(min(1.0, sqrt(h)));
  }
}

class _Interpolated {
  const _Interpolated({
    required this.aqi,
    required this.pm25,
    required this.pm10,
    required this.no2,
    required this.so2,
  });

  final int aqi;
  final double pm25;
  final double pm10;
  final double? no2;
  final double? so2;
}

