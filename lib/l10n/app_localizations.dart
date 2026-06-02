import 'package:flutter/material.dart';
import 'package:bishkek_air/l10n/ky_strings.dart';

/// Локализация: русский, English, кыргызча.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [
    Locale('ru'),
    Locale('en'),
    Locale('ky'),
  ];

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String _l(String ru, String en, String ky) {
    switch (locale.languageCode) {
      case 'en':
        return en;
      case 'ky':
        return ky;
      default:
        return ru;
    }
  }

  String _tr(String key, String ru, String en) =>
      _l(ru, en, kyStrings[key] ?? ru);

  // ——— Navigation ———
  String get navHome => _tr('navHome', 'Главная', 'Home');
  String get navMap => _tr('navMap', 'Карта', 'Map');
  String get navStats => _tr('navStats', 'Статистика', 'Statistics');
  String get navCities => _tr('navCities', 'Города', 'Cities');
  String get navHandbook => _tr('navHandbook', 'Справка', 'Guide');
  String get navSettings => _tr('navSettings', 'Настройки', 'Settings');

  // ——— Common ———
  String get appTitle => 'CleanAir KG';
  String get dash => '—';
  String get aqi => 'AQI';
  String get updatedAt => _tr('updatedAt', 'Обновлено', 'Updated');
  String get myLocation => _tr('myLocation', 'Моё местоположение', 'My location');
  String get cityLabel => _tr('cityLabel', 'Город', 'City');
  String get recordsCount => _tr('recordsCount', 'Записей за период', 'Records in period');
  String get selectedCity => _tr('selectedCity', 'Выбран', 'Selected');

  String cityAverageLabel(int count) {
    if (count == 1) {
      return _tr('cityAvg1', 'По 1 доступному датчику', 'From 1 available sensor');
    }
    return _l(
      'Среднее по $count датчикам',
      'Average of $count sensors',
      '$count датчиктын орточосу',
    );
  }

  String get cityAverageTitle =>
      _tr('cityAverageTitle', 'Среднее по городу', 'City average');
  String get sensorDetails =>
      _tr('sensorDetails', 'Детали датчика', 'Sensor details');

  String cityDisplayName(String internalName) {
    if (locale.languageCode == 'en') {
      const map = {
        'Бишкек': 'Bishkek',
        'Ош': 'Osh',
        'Джалал-Абад': 'Jalal-Abad',
        'Каракол': 'Karakol',
        'Нарын': 'Naryn',
        'Талас': 'Talas',
        'Баткен': 'Batken',
        'Токмок': 'Tokmok',
        'Кант': 'Kant',
      };
      return map[internalName] ?? internalName;
    }
    return internalName;
  }

  // ——— Home ———
  String get tempWeather =>
      _tr('tempWeather', 'Температура (погода)', 'Temperature (weather)');
  String get temp => _tr('temp', 'Температура', 'Temperature');
  String get humidityWeather =>
      _tr('humidityWeather', 'Влажность (погода)', 'Humidity (weather)');
  String get humidity => _tr('humidity', 'Влажность', 'Humidity');
  String get wind => _tr('wind', 'Ветер', 'Wind');
  String get pm25 => 'PM2.5';
  String windSpeedKmh(int v) => _l('$v км/ч', '$v km/h', '$v км/саат');
  String pm25Value(double v) =>
      _l('${v.toStringAsFixed(1)} мкг/м³', '${v.toStringAsFixed(1)} µg/m³', '${v.toStringAsFixed(1)} мкг/м³');

  // ——— AQI levels ———
  String aqiLevelLabel(int aqi) {
    if (aqi <= 50) return _tr('aqiGood', 'Хорошо', 'Good');
    if (aqi <= 100) return _tr('aqiModerate', 'Умеренно', 'Moderate');
    if (aqi <= 150) {
      return _tr('aqiSensitive', 'Нездорово для чувствительных', 'Unhealthy for sensitive groups');
    }
    if (aqi <= 200) return _tr('aqiUnhealthy', 'Нездорово', 'Unhealthy');
    if (aqi <= 300) return _tr('aqiVeryUnhealthy', 'Очень нездорово', 'Very unhealthy');
    return _tr('aqiHazardous', 'Опасно', 'Hazardous');
  }

  String get legendGood => _tr('legendGood', 'Хорошо', 'Good');
  String get legendModerate => _tr('legendModerate', 'Умеренно', 'Moderate');
  String get legendSensitive =>
      _tr('legendSensitive', 'Для чувствительных', 'Sensitive groups');
  String get legendUnhealthy => _tr('legendUnhealthy', 'Нездорово', 'Unhealthy');
  String get legendVeryUnhealthy =>
      _tr('legendVeryUnhealthy', 'Очень нездорово', 'Very unhealthy');
  String get legendHazardous => _tr('legendHazardous', 'Опасно', 'Hazardous');

  String healthAdvice(int aqi) {
    if (aqi <= 50) {
      return _l(
        'Качество воздуха удовлетворительное. Можно заниматься на улице.',
        'Air quality is satisfactory. Outdoor activities are fine.',
        'Аба сапаты жакшы. Көчөдө иш-аракет кылса болот.',
      );
    }
    if (aqi <= 100) {
      return _l(
        'Приемлемое качество. Чувствительным людям стоит сократить длительные нагрузки на улице.',
        'Acceptable quality. Sensitive people should limit prolonged outdoor exertion.',
        'Мүмкүн болгон сапат. Сезгич адамдар көчөдө узак убакыт болбошу керек.',
      );
    }
    if (aqi <= 150) {
      return _l(
        'Чувствительным группам следует сократить пребывание на улице. Остальным — умеренная активность.',
        'Sensitive groups should reduce time outdoors. Others: moderate activity.',
        'Сезгич топтор көчөдө аз убакыт өткөрүшү керек. Башкалар — орточо активдүүлүк.',
      );
    }
    if (aqi <= 200) {
      return _l(
        'Избегайте нагрузок на улице. Носите маску N95 при длительном пребывании вне помещений.',
        'Avoid outdoor exertion. Wear an N95 mask for long outdoor stays.',
        'Көчөдө күчтүү жүк таштабаңыз. Узак убакыт N95 маскасын кийиңиз.',
      );
    }
    if (aqi <= 300) {
      return _l(
        'Оставайтесь в помещении. Окна закрыты. Минимизируйте физическую активность на улице.',
        'Stay indoors. Keep windows closed. Minimize outdoor physical activity.',
        'Үйдө калгыла. Терезелерди жабыңыз. Көчөдөгү активдүүлүктү азайтыңыз.',
      );
    }
    return _l(
      'Опасный уровень! Не выходите на улицу без крайней необходимости. Используйте очиститель воздуха.',
      'Hazardous level! Avoid going outside unless necessary. Use an air purifier.',
      'Коркунучтуу деңгээл! Зарыл болбосо көчөгө чыкпаңыз. Аба тазалоочун колдонуңуз.',
    );
  }

  // ——— Weather ———
  String weatherDescription(int code) {
    if (code == 0) return _tr('weatherClear', 'Ясно', 'Clear');
    if (code <= 3) return _tr('weatherPartly', 'Переменная облачность', 'Partly cloudy');
    if (code <= 48) return _tr('weatherFog', 'Туман', 'Fog');
    if (code <= 57) return _tr('weatherDrizzle', 'Морось', 'Drizzle');
    if (code <= 67) return _tr('weatherRain', 'Дождь', 'Rain');
    if (code <= 77) return _tr('weatherSnow', 'Снег', 'Snow');
    if (code <= 82) return _tr('weatherShowers', 'Ливень', 'Rain showers');
    if (code <= 86) return _tr('weatherSnowShowers', 'Снегопад', 'Snow showers');
    if (code <= 99) return _tr('weatherStorm', 'Гроза', 'Thunderstorm');
    return _tr('weatherDefault', 'Погода', 'Weather');
  }

  String humidityStatus(int percent) {
    if (percent < 30) return _tr('humidityDry', 'Сухо', 'Dry');
    if (percent <= 60) return _tr('humidityComfort', 'Комфортно', 'Comfortable');
    if (percent <= 75) return _tr('humidityHumid', 'Влажно', 'Humid');
    return _tr('humidityVeryHumid', 'Очень влажно', 'Very humid');
  }

  String windStatus(double kmh) {
    if (kmh < 1) return _tr('windCalm', 'Штиль', 'Calm');
    if (kmh < 6) return _tr('windLight', 'Лёгкий ветер', 'Light breeze');
    if (kmh < 12) return _tr('windGentle', 'Слабый ветер', 'Gentle breeze');
    if (kmh < 25) return _tr('windModerate', 'Умеренный ветер', 'Moderate wind');
    if (kmh < 40) return _tr('windStrong', 'Сильный ветер', 'Strong wind');
    return _tr('windVeryStrong', 'Очень сильный', 'Very strong');
  }

  // ——— Banners ———
  String get disclaimerText => _tr(
        'disclaimer',
        'Данные невалидированы в реальном времени (unvalidated data). '
            'Используйте для ориентира, не для медицинских решений.',
        'Data is not validated in real time (unvalidated data). '
            'Use for reference only, not for medical decisions.',
      );

  String freshnessLabel(int minutes) {
    if (minutes <= 0) {
      return _tr('freshJustNow', 'Данные обновлены только что', 'Data updated just now');
    }
    return _l(
      'Данные обновлены $minutes мин назад',
      'Data updated $minutes min ago',
      'Маалымат $minutes мүн мурун жаңыланды',
    );
  }

  // ——— Map ———
  String get mapTitle => _tr('mapTitle', 'Карта качества воздуха', 'Air quality map');
  String get heatmapTooltip => _tr('heatmapTooltip', 'Тепловая карта', 'Heatmap');
  String get tapToZoom => _tr('tapToZoom', 'Нажмите для приближения', 'Tap to zoom in');
  String clusterSensors(int count) =>
      _l('$count датчиков', '$count sensors', '$count датчик');
  String markerSnippet(int aqi, String source) => 'AQI $aqi · $source';

  // ——— Analytics ———
  String get statsTitle => _tr('statsTitle', 'Статистика', 'Statistics');
  String get periodDay => _tr('periodDay', 'Сутки', 'Day');
  String get periodWeek => _tr('periodWeek', 'Неделя', 'Week');
  String get periodMonth => _tr('periodMonth', 'Месяц', 'Month');
  String cityStats(String city) => _l('Город: $city', 'City: $city', 'Шаар: $city');
  String notEnoughData(String city) => _l(
        'Пока недостаточно реальных данных для $city. '
            'Откройте главную карту/экран и подождите несколько обновлений.',
        'Not enough real data for $city yet. '
            'Open the home screen and wait for a few updates.',
        '$city үчүн азырынча жетиштүү маалымат жок. '
            'Башкы бетти ачып, бир нече жаңылоону күтүңүз.',
      );
  String get chartsNote => _tr(
        'chartsNote',
        'Графики построены по реальным замерам, накопленным в приложении.',
        'Charts are built from real measurements collected in the app.',
      );
  String get pm25ChartTitle =>
      _tr('pm25ChartTitle', 'PM2.5 (мкг/м³)', 'PM2.5 (µg/m³)');

  // ——— Locations ———
  String get citiesTitle => _tr('citiesTitle', 'Города', 'Cities');
  String selectedSnack(String city) =>
      _l('Выбран: $city', 'Selected: $city', 'Тандалды: $city');

  // ——— Handbook ———
  String get handbookTitle => _tr('handbookTitle', 'Справочник', 'Handbook');
  String get handbookSubtitle => _tr(
        'handbookSubtitle',
        'Ответы на частые вопросы\nи полезная информация',
        'Answers to common questions\nand useful information',
      );

  String get topicSmogTitle => _tr('topicSmogTitle', 'Что такое смог?', 'What is smog?');
  String get topicSmogSubtitle => _tr(
        'topicSmogSubtitle',
        'Понятное объяснение и основные факты',
        'Clear explanation and key facts',
      );
  String get topicSmogBody => _l(
        'Смог — это видимое загрязнение воздуха смесью дыма и тумана. '
            'В Бишкеке основные источники: угольное отопление зимой, '
            'транспорт, пыль и сжигание отходов.\n\n'
            'Частицы PM2.5 очень мелкие и проникают глубоко в лёгкие и кровоток. '
            'Длительное воздействие повышает риск заболеваний дыхательных путей '
            'и сердечно-сосудистой системы.',
        'Smog is visible air pollution — a mix of smoke and fog. '
            'In Bishkek, main sources include coal heating in winter, '
            'traffic, dust, and waste burning.\n\n'
            'PM2.5 particles are very fine and penetrate deep into the lungs and bloodstream. '
            'Long-term exposure increases the risk of respiratory and cardiovascular disease.',
        'Смог — түтүүнүн жана тумандын аралашмасынан болгон көрүнүүчү абанын булгануусу. '
            'Бишкекте негизги булактар: кышта көмүр менен жылытуу, '
            'транспорт, чаң жана таштандыны күйгүзүү.\n\n'
            'PM2.5 бөлүкчөлөрү өтө майда жана өпкөгө, канга терең кириет. '
            'Узак мөөнөттүү таасир дем алуу жана жүрөк-тамыр ооруларынын тобокелин жогорулатат.',
      );

  String get topicInversionTitle =>
      _tr('topicInversionTitle', 'Температурная инверсия', 'Temperature inversion');
  String get topicInversionSubtitle => _tr(
        'topicInversionSubtitle',
        'Причины, последствия и примеры',
        'Causes, effects, and examples',
      );
  String get topicInversionBody => _l(
        'В холодные месяцы над долиной образуется «крышка» из более тёплого воздуха. '
            'Она не даёт загрязнителям подниматься и рассеиваться.\n\n'
            'Именно в такие дни AQI в Бишкеке часто резко растёт, '
            'особенно в утренние и вечерние часы при слабом ветре.',
        'In cold months, a layer of warmer air forms a “lid” over the valley. '
            'It traps pollutants and prevents them from dispersing.\n\n'
            'On such days, AQI in Bishkek often rises sharply, '
            'especially in the morning and evening when wind is weak.',
        'Суук айларда өрөөнүн үстүндө ысык аба «тамгак» түзөт. '
            'Ал булганткычтардын көтөрүлүшүнө жана таралуусуна тоскоолдук кылат.\n\n'
            'Мындай күндөрү Бишкекте AQI көбүнчө күрт өсөт, '
            'атайын эртең менен жана кечке жеңил желде.',
      );

  String get topicWhoTitle => _tr('topicWhoTitle', 'Рекомендации ВОЗ', 'WHO recommendations');
  String get topicWhoSubtitle => _tr(
        'topicWhoSubtitle',
        'Официальные рекомендации по качеству воздуха',
        'Official air quality guidance',
      );
  String get topicWhoBody => _l(
        'ВОЗ рекомендует суточный уровень PM2.5 не выше 15 мкг/м³ '
            'и годовой средний — не выше 5 мкг/м³.\n\n'
            'При превышении норм сокращайте время на улице, '
            'используйте маски класса N95/FFP2, проветривайте дом '
            'в часы с более низким AQI и следите за данными датчиков.',
        'WHO recommends a daily PM2.5 level not above 15 µg/m³ '
            'and an annual average not above 5 µg/m³.\n\n'
            'When limits are exceeded, reduce outdoor time, '
            'use N95/FFP2 masks, ventilate your home during lower-AQI hours, '
            'and follow sensor data.',
        'ДДС күнүмдүк PM2.5 15 мкг/м³ дан жогору эмес деп сунуштайт, '
            'жылдык орточо — 5 мкг/м³ дан ашпашы керек.\n\n'
            'Чектер ашылса, көчөдө аз убакыт өткөрүңүз, '
            'N95/FFP2 маскасын кийиңиз, AQI төмөн сааттарда үйдү желдетиңиз '
            'жана датчиктердин маалыматын көз салыңыз.',
      );

  String get topicAqiTitle => _tr('topicAqiTitle', 'Шкала AQI', 'AQI scale');
  String get topicAqiSubtitle => _tr(
        'topicAqiSubtitle',
        'Индекс качества воздуха и его уровни',
        'Air quality index and its levels',
      );
  String get topicAqiBody => _l(
        '0–50 — хорошо\n'
            '51–100 — умеренно\n'
            '101–150 — нездорово для чувствительных групп\n'
            '151–200 — нездорово\n'
            '201–300 — очень нездорово\n'
            '300+ — опасно\n\n'
            'Цвет индикатора в приложении соответствует этой шкале.',
        '0–50 — good\n'
            '51–100 — moderate\n'
            '101–150 — unhealthy for sensitive groups\n'
            '151–200 — unhealthy\n'
            '201–300 — very unhealthy\n'
            '300+ — hazardous\n\n'
            'The app indicator color matches this scale.',
        '0–50 — жакшы\n'
            '51–100 — орточо\n'
            '101–150 — сезгич топтор үчүн зыян\n'
            '151–200 — зыян\n'
            '201–300 — абдан зыян\n'
            '300+ — коркунучтуу\n\n'
            'Колдонмодогу индикатордун түсү ушул шкалага дал келет.',
      );

  // ——— Settings ———
  String get settingsTitle => _tr('settingsTitle', 'Настройки', 'Settings');
  String get themeAppearance => _tr('themeAppearance', 'Тема', 'Theme');
  String get themeLight => _tr('themeLight', 'Светлая', 'Light');
  String get themeDark => _tr('themeDark', 'Тёмная', 'Dark');
  String get themeSystem => _tr('themeSystem', 'Система', 'System');
  String get language => _tr('language', 'Язык', 'Language');
  String get languageRu => 'Русский';
  String get languageEn => 'English';
  String get languageKy => _tr('languageKy', 'Кыргызча', 'Kyrgyz');
  String get tempCelsius => _tr('tempCelsius', 'Температура в °C', 'Temperature in °C');
  String get celsius => _tr('celsius', 'Цельсий', 'Celsius');
  String get fahrenheit => _tr('fahrenheit', 'Фаренгейт', 'Fahrenheit');
  String get notifyInterval =>
      _tr('notifyInterval', 'Интервал уведомлений', 'Notification interval');
  String notifyIntervalSubtitle(int min) => _l(
        'Не чаще чем раз в $min мин.',
        'No more than once every $min min.',
        '$min мүнөттөн көп эмес.',
      );
  String notifySliderLabel(int min) => _l('$min мин', '$min min', '$min мүн');
  String get aboutSubtitle => _tr(
        'aboutSubtitle',
        'Версия 1.0.0 · Мониторинг воздуха в КР',
        'Version 1.0.0 · Air monitoring in Kyrgyzstan',
      );

  // ——— Sensor details ———
  String get pollutantConcentrations => _tr(
        'pollutantConcentrations',
        'Концентрации загрязнителей',
        'Pollutant concentrations',
      );
  String get limitsComparison => _tr(
        'limitsComparison',
        'Сравнение: зелёная метка — норма ВОЗ, оранжевая — местный ПДК (КР).',
        'Comparison: green — WHO limit, orange — local limit (KG).',
      );
  String whoLimit(double v) => _l('ВОЗ: $v', 'WHO: $v', 'ДДС: $v');
  String pdkLimit(double v) => _l('ПДК: $v', 'Limit: $v', 'Чек: $v');
  String get unitUg => _tr('unitUg', 'мкг/м³', 'µg/m³');

  // ——— Sensor sources ———
  String sensorSourceLabel(String key) {
    switch (key) {
      case 'moveGreen':
        return 'MoveGreen';
      case 'airKaz':
        return 'AirKaz';
      case 'usEmbassy':
        return _tr('usEmbassy', 'Посольство США', 'US Embassy');
      case 'estimate':
        return _tr('gridEstimate', 'Оценка по сетке', 'Grid estimate');
      default:
        return key;
    }
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.supportedLocales
          .any((l) => l.languageCode == locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

/// Удобный доступ: `context.l10n`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
