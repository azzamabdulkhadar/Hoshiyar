<p align="center">
  <img src="docs/banner.png" alt="Hoshiyar: check before you trust" width="100%">
</p>

<p align="center">
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-4529d9?style=flat-square"></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.41-02569B?style=flat-square&logo=flutter&logoColor=white">
  <img alt="Platform: Android" src="https://img.shields.io/badge/platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white">
  <img alt="Works offline" src="https://img.shields.io/badge/works-offline-12B76A?style=flat-square">
  <img alt="PRs welcome" src="https://img.shields.io/badge/PRs-welcome-0796C8?style=flat-square">
</p>

**Hoshiyar** (ہوشیار, "alert" or "on your guard" in Urdu) is a free, open-source scam checker for your phone. Paste or share a suspicious message, link, email or phone number, and Hoshiyar gives it a risk score from 0 to 100. It also shows each red flag it found and explains it in your own language.

It was built with scams common in Pakistan in mind, such as fake prize draws, fake Easypaisa and JazzCash alerts, fake BISP payments and "send the code back" tricks. The checks are general enough to be useful anywhere.

Everything runs on the device. There is no server, no account and no tracking.

## Screenshots

<p align="center">
  <img src="docs/screens.png" alt="Home, result, history, learn and settings screens" width="100%">
</p>

## Features

**Check anything suspicious**
- **Messages**: SMS and WhatsApp text. Scam phrases are highlighted inside the message.
- **Links**: spots look-alike domains, shortened links, raw IP addresses, odd endings and look-alike characters.
- **Emails**: compares the sender, display name and reply-to address, and reads SPF/DKIM/DMARC results if you paste the headers.
- **Calls**: checks the number (international, high-risk country codes, personal number claiming to be a bank) and what the caller asked for.
- **Share straight in**: use Android's Share menu in WhatsApp, SMS or Gmail and choose *Check with Hoshiyar*. The app works out what kind of content it is.

**Understand the result**
- A risk score, a verdict (*Looks safe*, *Be careful*, *Likely scam*) and every red flag explained in plain words.
- Concrete advice for what to do next, plus the official helpline of the company being imitated.
- **Listen** reads the result aloud, which helps people who struggle to read.
- **Warn family** turns the result into a shareable image card.
- **Report** opens PTA (SMS 9000) and NCCIA (1799) so you can report the scam.

**Keep track and learn**
- **History** is stored only on your phone. Filter it by type (messages, links, emails, calls) and by verdict.
- **Learn** has the common scam types and a "Scam or safe?" quiz.

**Made for everyone in the family**
- Five languages: English, Urdu (اردو), Roman Urdu, Hindi (हिन्दी) and Arabic (العربية). Urdu and Arabic use right-to-left layouts.
- **Simple mode** makes text bigger and shows fewer options, for parents and grandparents.
- Light and dark mode, plus four color themes: Hoshiyar, Abalone Shell, Blue Tang and Leaf Sheep Sea Slug.

### Optional AI second opinion

Hoshiyar never needs the internet to check something. If you want a second opinion, you can add your own free [Google Gemini API key](https://aistudio.google.com/apikey) in Settings and tap **AI deep check** on a result. The text is sent straight from your phone to Google using your key, and only after you confirm. The key is kept in the Android keystore.

## How it works

```
Pasted or shared text
        |
  autoDetect()  ->  message | link | email | call
        |
  Text rules (EN, Roman Urdu, Urdu, Hindi, Arabic)
  Link analyzer   Email analyzer   Call analyzer
  Brand data: official domains, SMS sender IDs, helplines
        |
  Findings, each with a weight  ->  score 0-100  ->  verdict
```

The offline engine in [`lib/engine`](lib/engine) is plain Dart with no network access, and it gives the same result every time for the same input. Each finding has an id, a weight and the exact text ranges it matched. A score of 25 or more is *Be careful* and 60 or more is *Likely scam*. Good signs, such as a message coming from a company's real sender ID, lower the score.

## Privacy

- No account, no analytics, no ads and no server run by this project.
- Checks and history stay on your device. Delete them any time from the History screen.
- The only network request the app makes is the optional AI deep check, with your own key. The `INTERNET` permission exists for that reason alone.

## Getting started

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.41 or newer (Dart 3.11) and an Android device or emulator.

```bash
git clone https://github.com/azzamabdulkhadar/Hoshiyar.git
cd Hoshiyar
flutter pub get
flutter run
```

Build an installable APK:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

> The Dart package is still named `scam_shield` (the project's original name) and the Android package is `com.scamshield.scam_shield`. The app itself is called Hoshiyar.

## Project structure

```
lib/
  engine/     Offline scam engine: rules, link/email/call analyzers, brand data
  ai/         Optional Gemini client (uses the user's own API key)
  l10n/       Translations: strings_en, _ur, _rur, _hi, _ar
  ui/
    screens/  Home, check, result, history, learn, quiz, settings, onboarding
    theme.dart  Color palettes and the Material theme
  app_state.dart  Preferences, history and settings storage
tool/icon/    Script that renders the app icon PNGs
docs/         README images
```

## Contributing

Contributions are welcome, especially from people who know the scams in their own country. Open an issue first for larger changes.

| I want to... | Where to look |
| --- | --- |
| Add or tune a scam phrase | `textRules` in [`lib/engine/rules.dart`](lib/engine/rules.dart). Each rule has a weight and a list of patterns in any supported language. |
| Add a bank, wallet or government brand | `brands` in [`lib/engine/official_data.dart`](lib/engine/official_data.dart). Add its official domains, SMS sender IDs and helpline. Please verify them against the brand's own website. |
| Add a language | Copy `lib/l10n/strings_en.dart` to `strings_xx.dart`, translate the values, then register it in `appLanguages` and `_tables` in [`lib/l10n/l10n.dart`](lib/l10n/l10n.dart). Missing keys fall back to English. |
| Add a color theme | Add an `AppPalette` to [`lib/ui/theme.dart`](lib/ui/theme.dart) and list it in `AppPalette.all`. |
| Regenerate the app icon | `node tool/icon/build_icons.js` (needs Microsoft Edge on Windows), then `dart run flutter_launcher_icons`. |

Before opening a pull request, run `flutter analyze` and make sure the app still builds.

## Known limitations

- Hoshiyar gives an **estimate, not a guarantee**. A clean result does not prove something is safe, and a scam can use wording the rules do not know yet.
- Rules and brand data are strongest for Pakistan. Coverage for other countries needs community help.
- Android is the supported platform. The Share-menu feature uses Android-specific code, and iOS builds have not been tested.
- The project has no automated tests yet. Tests for the engine would be a very welcome contribution.

## Disclaimer

When in doubt, do not reply, click or pay. Contact the company through the number printed on your card or on its official website.

## License

Released under the [MIT License](LICENSE).
