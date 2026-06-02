import 'package:bishkek_air/models/sensor_station.dart';

class AirQuality {
  const AirQuality({
    required this.aqi,
    required this.pm25,
    required this.pm10,
    this.no2,
    this.so2,
    this.temperature,
    this.humidity,
    this.stationName,
    this.city,
    this.updatedAt,
    this.isCityAverage = false,
    this.stationCount,
  });

  final int aqi;
  final double pm25;
  final double pm10;
  final double? no2;
  final double? so2;
  final double? temperature;
  final double? humidity;
  final String? stationName;
  final String? city;
  final DateTime? updatedAt;
  final bool isCityAverage;
  final int? stationCount;

  /// Среднее арифметическое по списку датчиков / станций.
  factory AirQuality.fromStations({
    required List<SensorStation> stations,
    required String city,
  }) {
    if (stations.isEmpty) {
      throw ArgumentError('stations must not be empty');
    }

    double avg(Iterable<double> values) =>
        values.reduce((a, b) => a + b) / stations.length;

    double? avgOptional(Iterable<double?> values) {
      final list = values.whereType<double>().toList();
      if (list.isEmpty) return null;
      return list.reduce((a, b) => a + b) / list.length;
    }

    final aqiValues = stations.map((s) => s.aqi).toList();
    final avgAqi = (aqiValues.reduce((a, b) => a + b) / stations.length).round();

    return AirQuality(
      aqi: avgAqi,
      pm25: avg(stations.map((s) => s.pm25)),
      pm10: avg(stations.map((s) => s.pm10)),
      no2: avgOptional(stations.map((s) => s.no2)),
      so2: avgOptional(stations.map((s) => s.so2)),
      city: city,
      isCityAverage: true,
      stationCount: stations.length,
      updatedAt: DateTime.now(),
    );
  }

  AirQuality copyWith({
    int? aqi,
    double? pm25,
    double? pm10,
    double? no2,
    double? so2,
    double? temperature,
    double? humidity,
    String? stationName,
    String? city,
    DateTime? updatedAt,
    bool? isCityAverage,
    int? stationCount,
  }) {
    return AirQuality(
      aqi: aqi ?? this.aqi,
      pm25: pm25 ?? this.pm25,
      pm10: pm10 ?? this.pm10,
      no2: no2 ?? this.no2,
      so2: so2 ?? this.so2,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      stationName: stationName ?? this.stationName,
      city: city ?? this.city,
      updatedAt: updatedAt ?? this.updatedAt,
      isCityAverage: isCityAverage ?? this.isCityAverage,
      stationCount: stationCount ?? this.stationCount,
    );
  }

  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final iaqi = data['iaqi'] as Map<String, dynamic>? ?? {};
    final city = data['city'] as Map<String, dynamic>?;

    double? readIaqi(String key) {
      final v = iaqi[key];
      if (v is Map && v['v'] != null) return (v['v'] as num).toDouble();
      return null;
    }

    return AirQuality(
      aqi: (data['aqi'] as num?)?.toInt() ?? 0,
      pm25: readIaqi('pm25') ?? 0,
      pm10: readIaqi('pm10') ?? 0,
      no2: readIaqi('no2'),
      so2: readIaqi('so2'),
      temperature: readIaqi('t'),
      humidity: readIaqi('h'),
      stationName: city?['name'] as String?,
      city: city?['name'] as String?,
      updatedAt: data['time']?['s'] != null
          ? DateTime.tryParse(data['time']['s'] as String)
          : null,
    );
  }

  static AirQuality demo({String city = 'Бишкек'}) => AirQuality(
        aqi: 87,
        pm25: 28.5,
        pm10: 42.0,
        no2: 18.0,
        so2: 12.0,
        temperature: 12.0,
        humidity: 45.0,
        city: city,
        isCityAverage: true,
        stationCount: 8,
        updatedAt: DateTime.now(),
      );
}
