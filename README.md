<div align="center">

<img src="docs/banner.webp" alt="KIRAA on three phones: tasbih, the home screen and widgets" width="100%">

# KIRAA

**Prayer times, Qibla and Quran under a living sky.**

[![Build APK](https://github.com/project0day/kiraa/actions/workflows/build.yml/badge.svg)](https://github.com/project0day/kiraa/actions/workflows/build.yml)
[![Release](https://img.shields.io/github/v/release/project0day/kiraa?color=D9B77A)](https://github.com/project0day/kiraa/releases/latest)
[![License: GPL v3](https://img.shields.io/badge/license-GPLv3-0D332F)](LICENSE)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-support-FF5E5B?logo=kofi&logoColor=white)](https://ko-fi.com/project0day)

[**Download the APK**](https://github.com/project0day/kiraa/releases/latest)

</div>

## What it does

| | |
|---|---|
| **Prayer times** | Calculated on the phone, 14 methods, corrections per prayer, Jumu'ah on Fridays |
| **Adhan** | A choice of voices, set per prayer, with a separate Fajr adhan; reminders 15 and 30 minutes before |
| **Living sky** | The sun, moon, stars and weather of your place on the home screen |
| **Qibla** | Compass and map with the direction to the Kaaba |
| **Quran** | All 114 surahs with translation and transcription, three reciters, offline downloads, sleep timer |
| **Memorizing** | Repeats each verse with a pause to say it aloud |
| **Prayer calendar** | The times of every day for a year ahead, with Hijri dates, Ramadan and both Eids |
| **Ramadan** | Countdown to suhoor and iftar, fasting calendar |
| **Every day** | Tasbih, azkar, the 99 names of Allah, mosques nearby |
| **Widgets** | 25 home screen widgets, many with a countdown to the second |

The app speaks Arabic (with a right-to-left layout), English, French, Italian, Russian and Spanish.

## Screens

<p align="center"><img src="docs/screens.webp" alt="Home, Qibla, Quran, reading, Ramadan and the 99 names" width="100%"></p>

### Widgets

<p align="center"><img src="docs/widgets.webp" alt="Home screen widgets in four color themes" width="100%"></p>

## Install

1. Open the [latest release](https://github.com/project0day/kiraa/releases/latest) and download the `.apk` file.
2. Open it on the phone and allow the installation from this source.
3. In KIRAA, allow notifications and exact alarms so that the reminders come on time.

## Privacy

No account, ads or analytics. Prayer times are calculated on the phone. The network is used only for:

- weather (Open-Meteo) and mosques (OpenStreetMap), which receive a rounded location;
- map tiles, which reveal the area you are looking at;
- recitations, streamed or downloaded.

## Build it yourself

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.44.3 and JDK 17.

```bash
git clone https://github.com/project0day/kiraa.git
cd kiraa
flutter pub get
flutter build apk --release --target-platform android-arm,android-arm64
```

Every push to `main` builds an APK in [Actions](https://github.com/project0day/kiraa/actions). A tag such as `v1.13.0` also publishes it as a release.

<details>
<summary>Signing releases with your own key</summary>

Without a key the APK is signed with a temporary one, and Android refuses to install one such build over another. Releases therefore require a key. Add these repository secrets: `KEYSTORE_BASE64` (the keystore file in base64), `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD`.

</details>

## Support

KIRAA is free and has no ads. If you like it, you can buy me a coffee:

[![Support me on Ko-fi](https://img.shields.io/badge/Support_me_on_Ko--fi-FF5E5B?style=for-the-badge&logo=kofi&logoColor=white)](https://ko-fi.com/project0day)

Or send crypto:

| Coin | Address |
|---|---|
| Ethereum (ETH) | `0xfFf9ADb3C3043B1ACdbA7A03390d3d290466698f` |
| Bitcoin (BTC) | `bc1qlp2l088jrcj9k970ngrdst2y6ep7st3pqydnt7` |
| Gram (TON) | `UQAvfvh141q7M2ZmPE6YCmTFQW6pdoUXVTGrM2YBpt4iqOBF`<br>Comment, required: `126120282` |

## Credits

| Material | Source | License |
|---|---|---|
| Quran translations, Latin transcription | [tanzil.net](https://tanzil.net) | terms of the translators |
| Cyrillic transcription | [alquran.cloud](https://alquran.cloud) | terms of the source |
| Recitations | [quranicaudio.com](https://quranicaudio.com), [everyayah.com](https://everyayah.com) | streamed, not included |
| Adhan | ejaz215 (CC BY 3.0), Aaqib Azeez (CC0), archive.org | as listed |
| Weather | [Open-Meteo](https://open-meteo.com) | CC BY 4.0 |
| Maps and mosques | © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors | ODbL |
| Places | [GeoNames](https://www.geonames.org) | CC BY 4.0 |
| Moon | NASA/GSFC/Arizona State University | |
| Stars | [d3-celestial](https://github.com/ofrohn/d3-celestial) | BSD-3 |
| Icons | [Phosphor](https://phosphoricons.com) | MIT |
| Fonts | Amiri, Aref Ruqaa, Inter, Playfair Display | SIL OFL |

## License

KIRAA is free software under the [GNU General Public License v3.0](LICENSE). The materials listed above keep their own licenses.
