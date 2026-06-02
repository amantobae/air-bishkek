import 'package:google_maps_flutter/google_maps_flutter.dart';

enum SensorSource { moveGreen, airKaz, usEmbassy, estimate }

class SensorStation {
  SensorStation({
    required this.id,
    required this.name,
    required this.position,
    required this.aqi,
    required this.pm25,
    required this.source,
    this.pm10 = 0,
    this.no2,
    this.so2,
  });

  final String id;
  final String name;
  final LatLng position;
  final int aqi;
  final double pm25;
  final double pm10;
  final double? no2;
  final double? so2;
  final SensorSource source;

  String sourceKey() {
    switch (source) {
      case SensorSource.moveGreen:
        return 'moveGreen';
      case SensorSource.airKaz:
        return 'airKaz';
      case SensorSource.usEmbassy:
        return 'usEmbassy';
      case SensorSource.estimate:
        return 'estimate';
    }
  }
}
