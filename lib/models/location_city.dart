class LocationCity {
  const LocationCity({
    required this.name,
    required this.lat,
    required this.lng,
    this.region,
  });

  final String name;
  final double lat;
  final double lng;
  final String? region;

  static const List<LocationCity> kyrgyzstanCities = [
    LocationCity(name: 'Бишкек', lat: 42.8746, lng: 74.5698, region: 'Чуй'),
    LocationCity(name: 'Ош', lat: 40.5283, lng: 72.7985, region: 'Ош'),
    LocationCity(name: 'Джалал-Абад', lat: 40.9333, lng: 73.0, region: 'Джалал-Абад'),
    LocationCity(name: 'Каракол', lat: 42.4907, lng: 78.3936, region: 'Иссык-Куль'),
    LocationCity(name: 'Нарын', lat: 41.4287, lng: 75.9911, region: 'Нарын'),
    LocationCity(name: 'Талас', lat: 42.5228, lng: 72.2427, region: 'Талас'),
    LocationCity(name: 'Баткен', lat: 40.0626, lng: 70.8194, region: 'Баткен'),
    LocationCity(name: 'Токмок', lat: 42.8419, lng: 75.3015, region: 'Чуй'),
    LocationCity(name: 'Кант', lat: 42.8906, lng: 74.8508, region: 'Чуй'),
  ];
}
