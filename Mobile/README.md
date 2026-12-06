# MINIDIZER — Flutter mobile client

This is a Flutter (Android/iOS) port of `eduanalyzer/client` (the React web
app). It is a **new client only** — the ASP.NET Core backend in
`eduanalyzer/server` is untouched and this app talks to the same two
endpoints the web app does. Nothing about the product, its branding, its
flow, or its API contract has changed; only the UI technology is different
(Flutter widgets instead of React + Tailwind).

## Why you need one setup step first

This sandbox doesn't have the Flutter SDK installed, so I couldn't run
`flutter create` or compile/verify this project. What's included is the
**`lib/` source tree, `pubspec.yaml`, assets, and config** — the part that
is actually the app. The `android/`, `ios/`, `web/`, etc. folders are
generated boilerplate that `flutter create` writes for every project and
don't contain app logic, so you generate them once on your own machine:

```bash
# 1. Unzip this into an empty folder, e.g. minidizer_mobile/
cd minidizer_mobile

# 2. Let Flutter generate the native platform folders in place
#    (this fills in android/, ios/, and so on — it will NOT touch
#    pubspec.yaml or lib/ since they already exist)
flutter create --project-name minidizer_mobile --org com.minidizer .

# 3. Install dependencies
flutter pub get

# 4. Point the app at your running backend (see below), then run
flutter run
```

If `flutter create` ever asks to overwrite a file, say no to `pubspec.yaml`
and `lib/main.dart` — those are the ones from this package.

## Pointing it at your backend

The app calls the same two endpoints as the web client:
`POST /api/assessments/generate` and `POST /api/assessments/analyze`
(see `lib/services/api_service.dart`). Start `server/` exactly as the main
README describes (`dotnet run`, default `http://localhost:5265`), then:

- **Android emulator**: `10.0.2.2` maps to your host machine, so run with
  ```bash
  flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5265
  ```
- **iOS simulator**: `localhost` works as-is, no flag needed.
- **Physical device**: use your computer's LAN IP, e.g.
  ```bash
  flutter run --dart-define=API_BASE_URL=http://192.168.1.23:5265
  ```
  and make sure the device and computer are on the same network, and that
  the backend's `ClientOrigins` / CORS policy allows it (or disable CORS
  restrictions for local dev, same as you would for a new web origin).
- **Deployed backend**: pass its public URL the same way.

Without `--dart-define`, it defaults to `http://localhost:5265`, same as
`server/Properties/launchSettings.json`.

## What maps to what

| Web (`client/src/...`) | Flutter (`lib/...`) |
|---|---|
| `types/index.ts` | `models/models.dart` (same camelCase JSON fields — no backend changes needed) |
| `context/AppContext.tsx` (+ `sessionStorage`) | `state/app_state.dart` (+ `shared_preferences`) |
| `services/aiService.ts` | `services/api_service.dart` |
| `services/fileTextExtractor.ts` (pdfjs-dist / mammoth) | `services/file_text_extractor.dart` (`syncfusion_flutter_pdf` / `docx_to_text`) |
| `i18n/locales/en.json`, `ar.json` | `assets/i18n/en.json`, `ar.json` (same files, copied as-is) + `l10n/app_localizations.dart` |
| `tailwind.config.js`, `index.css` | `theme/app_colors.dart`, `theme/app_theme.dart` (same hex values / fonts) |
| `components/*.tsx` | `widgets/*.dart` (one-to-one) |
| `pages/UploadPage.tsx` | `pages/upload_page.dart` |
| `pages/AssessmentPage.tsx` | `pages/assessment_page.dart` |
| `pages/AnalysisPage.tsx` | `pages/analysis_page.dart` |
| React Router (`/upload`, `/assessment/:id`, `/analysis/:id`) | `Navigator.push` between the three pages, carrying the assessment id the same way |

Behavior preserved from the web client:
- Same brand palette, fonts (Inter / Plus Jakarta Sans / Noto Sans Arabic /
  Noto Kufi Arabic via `google_fonts`), and MINIDIZER mark.
- Same English/Arabic copy, pulled from the identical `en.json`/`ar.json`.
- RTL layout flips automatically for Arabic (`Directionality` in `app.dart`),
  the same way the web app flips `dir="rtl"`.
- Same validation: files must be PDF/DOCX/TXT, extracted text under 80
  characters is rejected client-side before calling the backend.
- Same text-extraction limits: embedded PDF text only, no OCR — a
  scanned/image-only PDF won't yield text here either, matching the web
  client's `pdfjs-dist` behavior.
- State (current assessment, in-progress answers, analysis result) persists
  across app restarts via `shared_preferences`, mirroring the web client's
  `sessionStorage` persistence.

## Not yet verified

Because no Flutter SDK was available to build this in the sandbox:
- `flutter pub get` / `flutter analyze` / `flutter build` have **not** been
  run against this code. Package names and APIs (`fl_chart` RadarChart,
  `syncfusion_flutter_pdf`'s `PdfTextExtractor`, `docx_to_text`'s
  `docxToText`) were checked against their current published docs, but a
  real `flutter pub get` may still surface a version constraint to adjust.
- `syncfusion_flutter_pdf` ships under Syncfusion's Community License —
  free for individuals/small businesses under their published revenue
  threshold, but worth a quick look at
  https://www.syncfusion.com/sales/communitylicense if this app will be
  distributed commercially.
- Android/iOS permissions: `file_picker` generally needs no extra
  permission on modern Android/iOS for user-initiated file picking, but if
  you hit a permissions error, check `file_picker`'s own README for the
  platform setup it expects (it occasionally changes between versions).

Run `flutter analyze` after `flutter pub get` to catch anything
version-specific before your first `flutter run`.
