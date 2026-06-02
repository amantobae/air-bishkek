import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bishkek_air/models/air_quality.dart';
import 'package:bishkek_air/models/location_city.dart';
import 'package:bishkek_air/services/city_air_service.dart';
import 'package:bishkek_air/services/waqi_service.dart';

class AirHistoryPoint {
  const AirHistoryPoint({
    required this.timestamp,
    required this.city,
    required this.aqi,
    required this.pm25,
    required this.pm10,
  });

  final DateTime timestamp;
  final String city;
  final int aqi;
  final double pm25;
  final double pm10;
}

class AirQualityProvider extends ChangeNotifier {
  AirQualityProvider({
    WaqiService? waqi,
    CityAirService? cityAir,
  })  : _waqi = waqi ?? WaqiService(),
        _cityAir = cityAir ?? CityAirService(waqi: waqi ?? WaqiService());

  final WaqiService _waqi;
  final CityAirService _cityAir;

  AirQuality? _current;
  bool _loading = false;
  String? _error;
  LocationCity _selectedCity = LocationCity.kyrgyzstanCities.first;

  Timer? _foregroundTimer;
  bool _useGeo = false;
  double? _lastLat;
  double? _lastLng;
  final List<AirHistoryPoint> _history = [];

  AirQuality? get current => _current;
  bool get loading => _loading;
  String? get error => _error;
  LocationCity get selectedCity => _selectedCity;
  List<AirHistoryPoint> get history => List.unmodifiable(_history);
  double? get lastLat => _lastLat;
  double? get lastLng => _lastLng;
  bool get useGeo => _useGeo;

  Future<void> loadForCity(LocationCity city) async {
    _useGeo = false;
    _lastLat = null;
    _lastLng = null;
    _selectedCity = city;
    await _load(() => _cityAir.fetchAverageForCity(city));
  }

  Future<void> loadForCurrentLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
    _useGeo = true;
    _lastLat = pos.latitude;
    _lastLng = pos.longitude;
    await _load(
      () => _cityAir.fetchAverageNear(
        lat: pos.latitude,
        lng: pos.longitude,
        cityLabel: _selectedCity.name,
      ),
    );
  }

  Future<void> refresh() => _refreshCurrent();

  /// Обновляет данные в "foreground" каждые [interval].
  ///
  /// В фоне (background_fetch/iOS) реальное обновление ограничено ОС, поэтому
  /// этот авто-рефреш предназначен именно для когда приложение активно.
  void startForegroundAutoRefresh({Duration interval = const Duration(minutes: 1)}) {
    _foregroundTimer?.cancel();
    _foregroundTimer = Timer.periodic(interval, (_) {
      // Не блокируем UI: обновление делаем асинхронно.
      // Если уже идёт запрос, повтор не стартует.
      if (_loading) return;
      unawaited(_refreshCurrent());
    });
  }

  Future<void> _refreshCurrent() async {
    if (_useGeo && _lastLat != null && _lastLng != null) {
      await _load(
        () => _cityAir.fetchAverageNear(
          lat: _lastLat!,
          lng: _lastLng!,
          cityLabel: _selectedCity.name,
        ),
      );
      return;
    }
    await loadForCity(_selectedCity);
  }

  Future<void> _load(Future<AirQuality> Function() fetch) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _current = await fetch();
      _appendHistory(_current!, _selectedCity.name);
    } catch (e) {
      _error = e.toString();
      _current = AirQuality.demo(city: _selectedCity.name);
      _appendHistory(_current!, _selectedCity.name);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void _appendHistory(AirQuality air, String cityName) {
    final point = AirHistoryPoint(
      timestamp: DateTime.now(),
      city: cityName,
      aqi: air.aqi,
      pm25: air.pm25,
      pm10: air.pm10,
    );
    _history.add(point);

    // Оставляем буфер примерно за последние 31 день при минутной частоте.
    if (_history.length > 45000) {
      _history.removeRange(0, _history.length - 45000);
    }
  }

  @override
  void dispose() {
    _foregroundTimer?.cancel();
    _waqi.dispose();
    super.dispose();
  }
}
