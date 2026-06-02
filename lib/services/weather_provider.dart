import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bishkek_air/models/location_city.dart';
import 'package:bishkek_air/models/weather.dart';
import 'package:bishkek_air/services/open_meteo_service.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherProvider({OpenMeteoService? meteo}) : _meteo = meteo ?? OpenMeteoService();

  final OpenMeteoService _meteo;

  WeatherData? _current;
  bool _loading = false;
  String? _error;
  LocationCity _city = LocationCity.kyrgyzstanCities.first;
  bool _useGeo = false;
  double? _lastLat;
  double? _lastLng;

  WeatherData? get current => _current;
  bool get loading => _loading;
  String? get error => _error;
  LocationCity get city => _city;

  Future<void> loadForCity(LocationCity city) async {
    _useGeo = false;
    _lastLat = null;
    _lastLng = null;
    _city = city;
    await _load(() => _meteo.fetchCurrent(lat: city.lat, lng: city.lng));
  }

  Future<void> loadForCoordinates(double lat, double lng) async {
    _useGeo = true;
    _lastLat = lat;
    _lastLng = lng;
    await _load(() => _meteo.fetchCurrent(lat: lat, lng: lng));
  }

  Future<void> loadForCurrentLocation() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw OpenMeteoException('Нет доступа к геолокации');
    }
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.medium,
    );
    await loadForCoordinates(pos.latitude, pos.longitude);
  }

  Future<void> refresh() async {
    if (_useGeo && _lastLat != null && _lastLng != null) {
      await loadForCoordinates(_lastLat!, _lastLng!);
      return;
    }
    await loadForCity(_city);
  }

  Future<void> _load(Future<WeatherData> Function() fetch) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _current = await fetch();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _meteo.dispose();
    super.dispose();
  }
}
