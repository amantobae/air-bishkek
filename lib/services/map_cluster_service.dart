import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:bishkek_air/models/sensor_station.dart';

/// Группировка датчиков по сетке (аналог google_maps_cluster_manager).
class MapClusterService {
  MapClusterService({this.gridSize = 0.02});

  final double gridSize;

  List<MapCluster> cluster(
    List<SensorStation> stations,
    double zoom,
  ) {
    if (zoom >= 14) {
      return stations
          .map((s) => MapCluster(items: [s], center: s.position))
          .toList();
    }

    final buckets = <String, List<SensorStation>>{};
    for (final s in stations) {
      final key =
          '${(s.position.latitude / gridSize).floor()}_${(s.position.longitude / gridSize).floor()}';
      buckets.putIfAbsent(key, () => []).add(s);
    }

    return buckets.values.map((items) {
      final lat =
          items.map((e) => e.position.latitude).reduce((a, b) => a + b) /
              items.length;
      final lng =
          items.map((e) => e.position.longitude).reduce((a, b) => a + b) /
              items.length;
      return MapCluster(
        items: items,
        center: LatLng(lat, lng),
      );
    }).toList();
  }
}

class MapCluster {
  MapCluster({required this.items, required this.center});

  final List<SensorStation> items;
  final LatLng center;

  bool get isMultiple => items.length > 1;
  int get count => items.length;

  String get id => items.map((e) => e.id).join('_');
}
