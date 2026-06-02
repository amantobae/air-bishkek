import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:bishkek_air/constants/sensor_coordinates.dart';
import 'package:bishkek_air/l10n/app_localizations.dart';
import 'package:bishkek_air/models/location_city.dart';
import 'package:bishkek_air/models/sensor_station.dart';
import 'package:bishkek_air/screens/sensor_details_screen.dart';
import 'package:bishkek_air/services/pollution_interpolation_service.dart';
import 'package:bishkek_air/services/map_cluster_service.dart';
import 'package:bishkek_air/services/air_quality_provider.dart';
import 'package:bishkek_air/services/waqi_service.dart';
import 'package:bishkek_air/theme/app_theme_extension.dart';
import 'package:bishkek_air/utils/aqi_utils.dart';
import 'package:bishkek_air/widgets/disclaimer_banner.dart';
import 'package:provider/provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _radiusKm = 15.0;
  static const String _darkMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#0f1722"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#d1d5db"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#111827"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#1f2937"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#263242"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#172033"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#0b2942"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]}
]
''';

  static const String _lightMapStyle = '''
[
  {"elementType":"geometry","stylers":[{"color":"#f1f5f9"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#64748b"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#ffffff"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#e2e8f0"}]},
  {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#cbd5e1"}]},
  {"featureType":"poi","elementType":"geometry","stylers":[{"color":"#eef2f7"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#bae6fd"}]},
  {"featureType":"transit","stylers":[{"visibility":"off"}]}
]
''';

  bool? _appliedDarkStyle;

  final Completer<GoogleMapController> _mapController = Completer();
  final MapClusterService _clusterService = MapClusterService();
  final PollutionInterpolationService _interpolator =
      PollutionInterpolationService(radiusKm: _radiusKm, power: 2);
  final WaqiService _waqiService = WaqiService();
  late List<SensorStation> _stations;
  Set<Marker> _markers = {};
  Set<Polygon> _heatmapPolygons = {};
  bool _showHeatmap = true;
  double _zoom = 12;
  int _heatGridN = 12;
  LocationCity? _activeCity;

  @override
  void initState() {
    super.initState();
    _stations = bishkekSensorStations();
    _rebuildHeatmapSquares();
  }

  LatLng get _cityCenter {
    final city = _activeCity;
    if (city == null) {
      return const LatLng(42.8746, 74.5698);
    }
    return LatLng(city.lat, city.lng);
  }

  Future<void> _applyMapStyle(bool isDark) async {
    if (!_mapController.isCompleted) return;
    final controller = await _mapController.future;
    await controller.setMapStyle(isDark ? _darkMapStyle : _lightMapStyle);
    _appliedDarkStyle = isDark;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = context.l10n;
    final isDark = context.appTheme.isDark;
    if (_appliedDarkStyle != isDark) {
      _applyMapStyle(isDark);
    }
    _rebuildMarkers(l10n);

    final selectedCity = context.watch<AirQualityProvider>().selectedCity;
    if (_activeCity?.name != selectedCity.name) {
      _activeCity = selectedCity;
      _loadStationsForCity(selectedCity);
      _moveCameraToCity(selectedCity);
    }
  }

  Future<void> _moveCameraToCity(LocationCity city) async {
    if (!_mapController.isCompleted) return;
    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(city.lat, city.lng), 12),
    );
  }

  Future<void> _loadStationsForCity(LocationCity city) async {
    try {
      // Границы выбранного города с запасом.
      const delta = 0.16;
      final latMin = city.lat - delta;
      final lngMin = city.lng - delta;
      final latMax = city.lat + delta;
      final lngMax = city.lng + delta;
      final waqiStations = await _waqiService.fetchStationsByBounds(
        latMin: latMin,
        lngMin: lngMin,
        latMax: latMax,
        lngMax: lngMax,
      );
      if (!mounted) return;
      final isBishkek = city.name.toLowerCase() == 'бишкек';
      final fallbackLocal = isBishkek ? bishkekSensorStations() : <SensorStation>[];

      final merged = <String, SensorStation>{};
      for (final s in fallbackLocal) {
        merged[s.id] = s;
      }
      for (final s in waqiStations) {
        merged[s.id] = s;
      }

      // Если API не вернул станций по городу, создаём опорную точку из city AQI,
      // чтобы квадратная сетка смога всё равно отображалась.
      if (merged.isEmpty) {
        final cityAir = await _waqiService.fetchByCity(city.name);
        merged['city-${city.name}'] = SensorStation(
          id: 'city-${city.name}',
          name: '${city.name} (оценка)',
          position: LatLng(city.lat, city.lng),
          aqi: cityAir.aqi,
          pm25: cityAir.pm25 > 0 ? cityAir.pm25 : (cityAir.aqi * 0.45),
          pm10: cityAir.pm10 > 0 ? cityAir.pm10 : (cityAir.aqi * 0.70),
          no2: cityAir.no2,
          so2: cityAir.so2,
          source: SensorSource.estimate,
        );
      }

      setState(() {
        _stations = merged.values.toList();
        _heatGridN = -1; // форсируем перестроение сетки
        _rebuildHeatmapSquares();
        if (mounted) _rebuildMarkers(context.l10n);
      });
    } catch (_) {
      // При ошибке API оставляем локальный набор датчиков.
    }
  }

  int _gridNForZoom(double zoom) {
    if (zoom < 12) return 10;
    if (zoom < 14) return 14;
    return 18;
  }

  void _rebuildHeatmapSquares() {
    final gridN = _gridNForZoom(_zoom);
    if (_heatmapPolygons.isNotEmpty && gridN == _heatGridN) return;
    _heatGridN = gridN;

    // TODO: позже расширим на другие города, когда появятся координаты датчиков.
    final estimates = _interpolator.buildGridEstimates(
      stations: _stations,
      center: _cityCenter,
      gridN: gridN,
    );

    // Размер квадратной ячейки сетки.
    final latHalfCell = (_radiusKm * 1000 / 111320.0) / gridN;

    _heatmapPolygons = estimates.map((s) {
      final color = AqiUtils.colorForAqi(s.aqi);
      final lat = s.position.latitude;
      final lng = s.position.longitude;
      final adjustedLngHalfCell =
          (_radiusKm * 1000 /
                  (111320.0 *
                      (math.cos(lat * math.pi / 180.0).abs().clamp(0.2, 1.0)))) /
              gridN;

      return Polygon(
        polygonId: PolygonId('heat-${s.id}'),
        points: [
          LatLng(lat - latHalfCell, lng - adjustedLngHalfCell),
          LatLng(lat - latHalfCell, lng + adjustedLngHalfCell),
          LatLng(lat + latHalfCell, lng + adjustedLngHalfCell),
          LatLng(lat + latHalfCell, lng - adjustedLngHalfCell),
        ],
        fillColor: color.withOpacity(0.25),
        // Более заметные границы квадратов.
        strokeColor: color.withOpacity(0.65),
        strokeWidth: 2,
      );
    }).toSet();
  }

  void _rebuildMarkers(AppLocalizations l10n) {
    final clusters = _clusterService.cluster(_stations, _zoom);
    _markers = clusters.map((cluster) {
      if (cluster.isMultiple) {
        return Marker(
          markerId: MarkerId('cluster-${cluster.id}'),
          position: cluster.center,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: l10n.clusterSensors(cluster.count),
            snippet: l10n.tapToZoom,
          ),
          onTap: () => _animateTo(cluster.center, 15),
        );
      }
      final station = cluster.items.first;
      return Marker(
        markerId: MarkerId(station.id),
        position: station.position,
        icon: BitmapDescriptor.defaultMarkerWithHue(_hueForAqi(station.aqi)),
        infoWindow: InfoWindow(
          title: station.name,
          snippet: l10n.markerSnippet(
            station.aqi,
            l10n.sensorSourceLabel(station.sourceKey()),
          ),
        ),
        onTap: () => _openDetails(station),
      );
    }).toSet();
  }

  double _hueForAqi(int aqi) {
    if (aqi <= 50) return BitmapDescriptor.hueGreen;
    if (aqi <= 100) return BitmapDescriptor.hueYellow;
    if (aqi <= 150) return BitmapDescriptor.hueOrange;
    if (aqi <= 200) return BitmapDescriptor.hueRed;
    return BitmapDescriptor.hueViolet;
  }

  Future<void> _animateTo(LatLng target, double zoom) async {
    final controller = await _mapController.future;
    await controller.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
  }

  void _openDetails(SensorStation station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SensorDetailsScreen.fromStation(
          station: station,
          heroTag: 'aqi-${station.id}',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _waqiService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.appTheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(l10n.mapTitle),
        actions: [
          IconButton(
            icon: Icon(_showHeatmap ? Icons.layers : Icons.layers_outlined),
            tooltip: l10n.heatmapTooltip,
            onPressed: () => setState(() => _showHeatmap = !_showHeatmap),
          ),
        ],
      ),
      body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: DisclaimerBanner(),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: GoogleMap(
                    initialCameraPosition: const CameraPosition(
                      target: LatLng(42.8746, 74.5698),
                      zoom: 12,
                    ),
                    markers: _markers,
                    polygons: _showHeatmap ? _heatmapPolygons : {},
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    onMapCreated: (controller) {
                      _mapController.complete(controller);
                      _applyMapStyle(theme.isDark);
                    },
                    onCameraMove: (position) {
                      final newZoom = position.zoom;
                      if ((newZoom - _zoom).abs() > 0.5) {
                        _zoom = newZoom;
                        if (_showHeatmap) _rebuildHeatmapSquares();
                        setState(() => _rebuildMarkers(context.l10n));
                      }
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.glassBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.glassBorder),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _LegendChip(color: AqiUtils.colorForAqi(40), label: l10n.legendGood),
                    _LegendChip(color: AqiUtils.colorForAqi(80), label: l10n.legendModerate),
                    _LegendChip(
                      color: AqiUtils.colorForAqi(130),
                      label: l10n.legendSensitive,
                    ),
                    _LegendChip(color: AqiUtils.colorForAqi(180), label: l10n.legendUnhealthy),
                    _LegendChip(
                      color: AqiUtils.colorForAqi(240),
                      label: l10n.legendVeryUnhealthy,
                    ),
                    _LegendChip(color: AqiUtils.colorForAqi(320), label: l10n.legendHazardous),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: theme.backgroundSecondary.withOpacity(0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: theme.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.6),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: theme.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
