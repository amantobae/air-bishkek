/// Утилиты для иллюстрации погоды (коды WMO Open-Meteo).
enum WeatherSceneKind {
  clear,
  partlyCloudy,
  overcast,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
}

class WeatherSceneUtils {
  WeatherSceneUtils._();

  /// День: 06:00–20:59 по локальному времени (запасной вариант без API).
  static bool isDayFromLocalTime([DateTime? at]) {
    final h = (at ?? DateTime.now()).hour;
    return h >= 6 && h < 21;
  }

  static bool isDayFromApi({bool? isDay, DateTime? observedAt}) {
    if (isDay != null) return isDay;
    return isDayFromLocalTime(observedAt);
  }

  static WeatherSceneKind kindFromWmo(int code) {
    if (code == 0) return WeatherSceneKind.clear;
    if (code == 1) return WeatherSceneKind.partlyCloudy;
    if (code == 2 || code == 3) return WeatherSceneKind.overcast;
    if (code >= 45 && code <= 48) return WeatherSceneKind.fog;
    if (code >= 51 && code <= 57) return WeatherSceneKind.drizzle;
    if (code >= 61 && code <= 67) return WeatherSceneKind.rain;
    if (code >= 71 && code <= 77) return WeatherSceneKind.snow;
    if (code >= 80 && code <= 82) return WeatherSceneKind.rain;
    if (code >= 85 && code <= 86) return WeatherSceneKind.snow;
    if (code >= 95) return WeatherSceneKind.thunderstorm;
    return WeatherSceneKind.partlyCloudy;
  }

  static bool showSun(WeatherSceneKind kind, bool isDay) =>
      isDay && (kind == WeatherSceneKind.clear || kind == WeatherSceneKind.partlyCloudy);

  static bool showMoon(WeatherSceneKind kind, bool isDay) =>
      !isDay &&
      (kind == WeatherSceneKind.clear ||
          kind == WeatherSceneKind.partlyCloudy ||
          kind == WeatherSceneKind.overcast);

  static bool showClouds(WeatherSceneKind kind) =>
      kind == WeatherSceneKind.partlyCloudy ||
      kind == WeatherSceneKind.overcast ||
      kind == WeatherSceneKind.drizzle ||
      kind == WeatherSceneKind.rain ||
      kind == WeatherSceneKind.snow ||
      kind == WeatherSceneKind.thunderstorm;

  static bool showRain(WeatherSceneKind kind) =>
      kind == WeatherSceneKind.drizzle ||
      kind == WeatherSceneKind.rain ||
      kind == WeatherSceneKind.thunderstorm;

  static bool showSnow(WeatherSceneKind kind) => kind == WeatherSceneKind.snow;

  static bool showFog(WeatherSceneKind kind) => kind == WeatherSceneKind.fog;
}
