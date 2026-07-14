# Charge Kavach — Flutter App

This is a Flutter conversion of the original `charge_kavach.html` web app.
Every page, feature, and text string has been carried over 1:1:

- **Home** — logo splash + "Open Dashboard" button
- **Dashboard** — connect button, live Voltage/Power/Current/Energy/Cost,
  Output/Charging/Safety status, START/STOP/RESET controls
- **Charging** — animated progress ring (kWh or battery % if capacity is set),
  charging status, live duration timer
- **History** — auto-saved charging sessions with duration/energy/cost
- **Generate Bill** — Domestic/Commercial telescopic tariff slabs, duty,
  and a full bill breakdown (mirrors the JS `billEnergy()` logic exactly)
- **Settings** — dark/light theme, language (English/Telugu/Hindi),
  electricity rate, battery capacity, Bluetooth status, reset

Bluetooth (Nordic UART service), local storage (SharedPreferences in place of
localStorage), and all three languages (en/te/hi) are implemented exactly as
in the HTML version.

## Project layout

```
lib/
  main.dart                 — app entry point
  theme.dart                 — colors mirroring the CSS custom properties
  i18n/translations.dart      — en/te/hi strings (from the JS I18N object)
  models/                     — ChargingSession, AppSettings
  services/
    ble_service.dart          — Nordic UART BLE logic (flutter_blue_plus)
    storage_service.dart      — SharedPreferences (mirrors localStorage keys)
    bill_service.dart         — tariff slabs + billEnergy() port
  providers/app_state.dart    — global state (mirrors the JS global vars)
  screens/                    — one file per page
  widgets/                    — drawer, stat boxes, charging ring, etc.
assets/images/logo.png        — extracted from the embedded base64 logo
```

## Setup

```bash
cd charge_kavach_flutter
flutter pub get
flutter run
```

Android and iOS platform folders are included. Bluetooth permissions are already
configured in `android/app/src/main/AndroidManifest.xml` and
`ios/Runner/Info.plist`. Android uses Flutter's default `minSdk`, which is
above the BLE library's minimum requirement.

## Run

Use a real Android or iOS device for Bluetooth testing; simulators and emulators
usually cannot scan for nearby BLE devices.

## Notes on parity with the HTML version

- BLE UUIDs, packet format (`V:...,P:...,I:...,R:...,C:...,F:...`), and
  START/STOP/RESET commands are unchanged.
- Session start/stop detection, duration, and energy accumulation logic is
  a direct port of `updateSession()`/`closeSession()`.
- The bill slabs (Domestic/Commercial), duty rate, and reasoning sentence
  are ported line-for-line from `SLABS` and `billEnergy()`.
- All visible text (including the three languages) is in
  `lib/i18n/translations.dart`.
