# CleanAir KG

**CleanAir KG** is a Flutter mobile app for monitoring air quality across Kyrgyzstan. It combines live AQI data, weather context, an interactive sensor map, historical charts, and an educational handbook — with a premium glassmorphism UI, dark/light themes, and support for **English**, **Russian**, and **Kyrgyz**.

<p align="center">
  <img src="screenshots/Screenshot_1780422208.png" alt="Home screen — city AQI overview" width="280" />
</p>

---

## Features

| Area | What you get |
|------|----------------|
| **Home** | City-average AQI, health advice, live temperature/humidity/wind (Open-Meteo), PM2.5 card, pull-to-refresh, GPS |
| **Map** | Google Maps with WAQI sensors, clustering, optional heatmap grid, AQI color legend |
| **Details** | Per-sensor or city view: AQI ring, PM2.5/PM10/NO₂/SO₂ vs WHO and local (KG) limits |
| **Statistics** | AQI line chart & PM2.5 bar chart (day / week / month) via `fl_chart` |
| **Cities** | Quick switch between major KG cities (Bishkek, Osh, Jalal-Abad, Karakol, …) |
| **Handbook** | Expandable topics: smog, temperature inversion, WHO guidance, AQI scale |
| **Settings** | Light / dark / system theme, language, °C/°F, notification interval (15–120 min) |

**Data sources**

- [WAQI](https://aqicn.org/) — air quality & map stations  
- [Open-Meteo](https://open-meteo.com/) — current weather (no API key)

---

## Screenshots

### Home — AQI & weather

City-level AQI with freshness banner, health recommendations, and metric cards (weather-aware temperature illustration, humidity gauge, wind scene, PM2.5 ring).

<p align="center">
  <img src="screenshots/Screenshot_1780422208.png" alt="Home — AQI hero card" width="260" />
  &nbsp;
  <img src="screenshots/Screenshot_1780422210.png" alt="Home — weather metric cards" width="260" />
</p>

### Air quality map

Sensor markers and heatmap overlay for any selected city, with an AQI legend and layer toggle.

<p align="center">
  <img src="screenshots/Screenshot_1780422215.png" alt="Map — Bishkek" width="260" />
  &nbsp;
  <img src="screenshots/Screenshot_1780422253.png" alt="Map — Osh" width="260" />
</p>

### Sensor details

Tap a marker or the home AQI card to open pollutant breakdowns and WHO / local limit comparison.

<p align="center">
  <img src="screenshots/Screenshot_1780422219.png" alt="Sensor details — AQI and pollutants" width="280" />
</p>

### Cities, handbook & settings

<p align="center">
  <img src="screenshots/Screenshot_1780422225.png" alt="Cities list" width="200" />
  &nbsp;
  <img src="screenshots/Screenshot_1780422230.png" alt="Handbook" width="200" />
  &nbsp;
  <img src="screenshots/Screenshot_1780422232.png" alt="Settings" width="200" />
</p>

---

## Tech stack

- **Flutter** (Material 3) · **Provider** state management  
- **google_maps_flutter** · **fl_chart** · **geolocator** · **http**  
- **shared_preferences** · **firebase_core** / **firebase_messaging** (optional)  
- **background_fetch** (optional background refresh)

---

## Getting started

### Prerequisites

- Flutter SDK `>=3.1.3`
- Android Studio / Xcode for device builds
- [WAQI token](https://aqicn.org/data-platform/token/) (recommended for production)
- Google Maps API key (Android & iOS)

### Secrets (required for full functionality)

This repo does **not** ship API keys. Copy the examples and add your own values locally:

| Secret | Where to put it |
|--------|------------------|
| **WAQI token** | `--dart-define=WAQI_TOKEN=...` when running/building |
| **Google Maps (Android)** | `android/local.properties` → `GOOGLE_MAPS_API_KEY=...` ([example](android/local.properties.example)) |
| **Google Maps (iOS)** | Copy `ios/Flutter/Secrets.xcconfig.example` → `ios/Flutter/Secrets.xcconfig` |

See also [`.env.example`](.env.example) for a checklist.

```bash
cd bishkek_air
flutter pub get

# Android: create android/local.properties from local.properties.example
# iOS: copy ios/Flutter/Secrets.xcconfig.example → Secrets.xcconfig

flutter run --dart-define=WAQI_TOKEN=your_waqi_token_here
```

Without `WAQI_TOKEN`, the app uses demo AQI data. Without a Maps key, the map screen will not load tiles.

> **Publishing note:** If API keys were ever committed to Git, rotate them in [Google Cloud Console](https://console.cloud.google.com/) and at [aqicn.org](https://aqicn.org/data-platform/token/) before making the repository public.

### Firebase (optional)

Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) locally — both are **gitignored**. The app runs without Firebase if these files are missing.

**iOS background modes** (`Info.plist`): `fetch`, `remote-notification`.

---

## Project structure (high level)

```
lib/
├── screens/          # Home, map, analytics, cities, handbook, settings
├── widgets/          # Metric cards, banners, custom painters
├── services/         # WAQI, Open-Meteo, providers, settings
├── theme/            # Light/dark themes & AppThemeExtension
├── l10n/             # EN / RU / KY localizations
└── models/           # Air quality, weather, cities
```

---

## Disclaimer

Air quality data is **not validated in real time**. Values are for **reference only** and must not be used for medical decisions. See the in-app disclaimer banner on Home, Map, Analytics, and Details screens.

---

## License

This project is for educational / portfolio use unless otherwise specified by the author.
