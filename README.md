# Tajer

An offline-first mobile point-of-sale (POS) app for small shops, market stands,
and street vendors. It turns a phone into a barcode scanner and cash register,
so shops that can't afford dedicated POS hardware can still scan products,
ring up sales, track history, and issue receipts.

Tajer is designed specifically for the Algerian market, with Algerian Dinar
(DA) as the default currency, Arabic, French, and English support, and selling
workflows suited to neighborhood shops, mini-markets, and market vendors.

Built with Flutter. Designed to work fully offline, with multilingual support
(English, French, Arabic with RTL) and a focus on fast, low-tap interactions
during selling.

## Support Tajer

Tajer is free and developed in spare time. If it helps your shop, you can
buy me a coffee:

[![Support me on Ko-fi](https://storage.ko-fi.com/cdn/kofi2.png?v=3)](https://ko-fi.com/yacineboudebouz)

## Screenshots

<p align="center">
  <img src="screenshots/1.png" width="180" alt="Dashboard with today's revenue and quick actions" />
  <img src="screenshots/2.png" width="180" alt="POS register scanning a barcode" />
  <img src="screenshots/3.png" width="180" alt="Product inventory list" />
  <img src="screenshots/4.png" width="180" alt="Sales history ledger" />
  <img src="screenshots/5.png" width="180" alt="Revenue statistics with daily chart" />
</p>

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
- **Polish** — warm editorial design system, Iconsax icon set, purposeful
  page transitions (drill-down, workspace, receipt print), animated
  counters, and a branded splash screen. All animations respect the
  platform "reduce motion" setting.

## Roadmap / TODO

- [ ] Scan and validate barcodes for a broad selection of commonly sold
  Algerian products.
- [ ] Organize the verified products by name and category, then bundle them as
  the default starter catalog for new Tajer installations.

## Tech stack

- **Framework:** Flutter
- **State management:** Provider (`ChangeNotifier`)
- **Local database:** SQLite via `sqflite`, with schema migrations
- **Scanning:** `mobile_scanner`
- **Receipts:** `pdf` (PDF generation) + `share_plus` (sharing)
- **Files:** `file_picker`, `path_provider`
- **Localization:** `flutter_localizations` + `intl`, ARB files
- **Icons:** `iconsax_flutter` (centralized in `lib/core/theme/app_icons.dart`)
- **Fonts:** Cairo for Arabic, Playfair Display and Inter for
  English/French, used across the app and PDF receipts

## Tagged Android releases

Pushing any Git tag runs `.github/workflows/android-release.yml`. The workflow
analyzes and tests the app, then creates a GitHub release containing signed
APKs for `armeabi-v7a`, `arm64-v8a`, and `x86_64`, plus SHA-256 checksums.

The workflow uses these GitHub Actions secrets:

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_STORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

Keep the original keystore and its credentials safe. Every future update must
be signed with the same key. A release can be triggered with:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Contributing

Contributions are welcome! Feel free to open an issue for bugs or ideas, or
submit a pull request with improvements.

## License

Tajer is open-source software licensed under the [MIT License](LICENSE).
Bundled fonts retain their respective SIL Open Font License terms.

