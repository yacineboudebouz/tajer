# Sell Scan

An offline-first mobile point-of-sale (POS) app for small shops, market stands,
and street vendors. It turns a phone into a barcode scanner and cash register,
so shops that can't afford dedicated POS hardware can still scan products,
ring up sales, track history, and issue receipts.

Built with Flutter. Designed to work fully offline, with multilingual support
(English, French, Arabic with RTL) and a focus on fast, low-tap interactions
during selling.

## Features

- **Product management** — add, edit, duplicate, and delete products with
  name, price, barcode, category, stock, and image. Instant search, category
  filter chips, favorites, and sort options.
- **Barcode scanning** — camera-based scanning via `mobile_scanner` with torch
  toggle, front/back switching, sound and vibration feedback, and a scan
  overlay. Unknown barcodes prompt a quick add-to-cart or create-product flow.
- **POS selling** — live cart with quantity controls, multiple simultaneous
  carts (multiple customers), manual-price items for products without
  barcodes (eggs, produce, loose items), and a running total.
- **Payment** — received amount entry with automatic change calculation and
  quick-add denomination buttons.
- **Sales history** — sales grouped by date with search, detail view, and the
  ability to re-share a receipt for any past sale.
- **Statistics** — today / week / month revenue and sales counts, plus
  top-selling products.
- **PDF receipts** — thermal-style 80mm PDF generated with the `pdf` package,
  with configurable shop name, address, phone, and a thank-you footer. Arabic
  text is shaped and rendered RTL using a bundled font. Receipts can be
  shared (WhatsApp, Bluetooth, email, etc.) right after payment or from
  history.
- **Import / export / backup** — export products to JSON, create full backups
  (products, categories, sales, settings), import products with merge or
  replace, and restore backups. All shareable between devices.
- **Security** — optional PIN lock with a keypad gate on app launch.
- **Settings** — language, theme (light / dark / system), shop information,
  scanner feedback, and backup management.
- **Polish** — Material 3 design, Iconsax icon set, consistent page
  transitions, animated counters, staggered list entrances, and a branded
  splash screen. All animations respect the platform "reduce motion" setting.

## Tech stack

- **Framework:** Flutter
- **State management:** Provider (`ChangeNotifier`)
- **Local database:** SQLite via `sqflite`, with schema migrations
- **Scanning:** `mobile_scanner`
- **Receipts:** `pdf` (PDF generation) + `share_plus` (sharing)
- **Files:** `file_picker`, `path_provider`
- **Localization:** `flutter_localizations` + `intl`, ARB files
- **Icons:** `iconsax_flutter` (centralized in `lib/core/theme/app_icons.dart`)
- **Fonts:** Almarai (bundled, for Arabic-capable PDF receipts)

## Project structure

```
lib/
  core/          # constants, theme (colors, theme, icons), utils (formatting, animations)
  data/          # models, datasources (SQLite helper)
  l10n/          # ARB files + generated localizations
  providers/     # ChangeNotifier state (product, cart, sales, settings, backup, ...)
  services/      # backup, receipt generation, receipt sharing
  screens/       # UI by feature (dashboard, pos, products, sales, statistics, settings, splash)
  widgets/       # reusable + specific widgets (animated counter, shimmer, scanner overlay, ...)
```

## Getting started

Requirements: a recent Flutter SDK and the Android/iOS tooling you intend to
target.

```bash
flutter pub get
flutter gen-l10n        # generate localization files from the ARB files
flutter run
```

For a clean build (recommended after changing the application ID or assets):

```bash
flutter clean && flutter pub get
flutter run
```

### Common commands

```bash
flutter run                 # run on a connected device/emulator
flutter build apk --release # release Android APK
flutter build ios           # iOS (requires macOS + Xcode)
flutter analyze             # static analysis
flutter test                # run tests
```

### Regenerating launcher icons

Launcher icons are generated from `sellscan.png` via `flutter_launcher_icons`:

```bash
dart run flutter_launcher_icons
```

## Configuration

- **Application ID:** `com.scansell.app` (Android `applicationId` / iOS bundle
  identifier).
- **Display name:** "Sell Scan".
- **Shop information** (printed on receipts) is configured in
  Settings → Shop Information.
- **Currency** defaults to DA (Algerian Dinar) and is configurable in settings.

## Languages

- English (default), French, Arabic (RTL). Translations live in `lib/l10n/`
  as `app_en.arb`, `app_fr.arb`, `app_ar.arb`; regenerate with
  `flutter gen-l10n` after editing them.

