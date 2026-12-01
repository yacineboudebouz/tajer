# Dr. Unslopovich's diagnosis

Verdict: A shop app where the till is two taps away from the home tab and four taps away from every other tab, the list throws itself back to the top whenever you tap a heart, and the money is printed in a green that barely clears the paper.

Stack: Flutter 3 / Material 3, Android + iOS, Arabic-first (RTL), SQLite, Provider
Reviewed: POS (scan → cart → pay), Products list, Statistics, Sales history. From the committed screenshots (Aug 31) plus source; app not run.
Score: 11/24 Admitted — Task path 2 · Truth 1 · Native fit 2 · States 2 · Access 2 · Specificity 2
Performance: Not profiled. Static leads: full list refetch on every mutation (see Critical), and `ListView` chip rows rebuilt on each filter change.

## Critical

- `lib/screens/dashboard/dashboard_screen.dart:129` The POS is not in the bottom bar, and the FAB that opens it is only rendered while `_currentIndex == 0`. A cashier standing on Products, Sales or Statistics has no way to start a sale without first going Home. In a till app the till is the one thing that must be reachable from everywhere. → Show the POS FAB on every tab, or make POS a nav destination (Ask first).
- `lib/providers/product_provider.dart:186` `_runMutation` calls `loadProducts()` after every change, and `loadProducts()` sets `_isLoading`, which `lib/screens/products/products_screen.dart:119` renders as the full shimmer skeleton. So tapping a favourite heart blanks the list, refetches page 1, and drops the scroll position: favourite something on page 3 and you are thrown back to the top. Delete, edit price, update stock all do the same. → Mutate `_products` in place and notify; only reload on explicit refresh.
- `lib/providers/product_provider.dart:60` Provider errors are captured into `_error` and no screen reads it. Combined with `lib/screens/products/product_form_screen.dart:212`, which calls `addProduct(...)` without awaiting and pops the form immediately, a failed insert (bad category foreign key, duplicate barcode, disk full) looks exactly like a successful save. The shop finds out later. → Await the save, keep the form open and show the error; render `provider.error` at the top of the affected screen.
- `lib/core/theme/app_colors.dart:6` `lightPrimary` #4CAF50 with white text is 2.81:1, below AA for large text and far below it for body. That pairing is the AppBar title on every screen and the cart total (`lib/screens/pos/pos_screen.dart:341`), the product price (`products_screen.dart:297`) and the change/total on the payment screen — the numbers a cashier reads all day in average shop lighting. → Keep #4CAF50 for fills and the FAB, but use a darker primary (#2E7D32 is 4.5:1) for text and money.

## Noticeable

- `lib/screens/products/products_screen.dart:125` An empty search renders "No products yet / Add your first product". Search for a typo and the app tells you your catalogue is empty. `lib/screens/sales/sales_history_screen.dart:92` does the same with "No sales yet". → Add a `noResults` string and a distinct state whenever a query or filter is active; `lib/l10n/app_en.arb` has no such key today.
- `lib/screens/pos/cart_item_tile.dart:63` The row prints the unit price under the name and the line total on the end. At quantity 1 that is the same number twice (visible in `screenshots/2.jpg`); at quantity 3 there are three numbers and nothing says which is which. → One line, `3 × DA 30`, plus the line total once.
- `lib/core/theme/app_icons.dart:47` The two most-used POS actions carry the wrong pictures: manual price is `Iconsax.edit` (a pencil, which everywhere means "edit") and switch camera is `Iconsax.convert`, which renders as a slashed circle reading "camera off" — see `screenshots/2.jpg`. Tooltips do not exist on a phone. → `Iconsax.money_add` or a price tag for the manual entry, a rotate-camera icon for the switch, and a text label under each.
- `lib/screens/dashboard/dashboard_screen.dart:93` `labelBehavior: alwaysHide` overrides the theme, which deliberately sets `alwaysShow` at `lib/core/theme/app_theme.dart:103`. Five unlabelled icons where receipt (sales), bar chart (statistics) and cube (products) are guesses. → Delete the override.
- `lib/screens/statistics/daily_revenue_chart.dart:291` With a week of zero revenue the y labels are `[maxLabel, middleLabel, '0']` = "0","0","0" and every bar is skipped, so the card shows three stray rules and a large blank (exactly `screenshots/3.jpg`). → Draw an empty state when `maximum <= 0`.
- `lib/screens/statistics/daily_revenue_chart.dart:150` The weekday axis is seven `Expanded` labels at `maxLines: 1`; Arabic weekday names are wider than one seventh of the card and clip into each other ("الثلاثاء الأربعاء الخميس…" runs together in the screenshot). → Show every other day, or `DateFormat.E` with a shorter form, and let the axis scroll.
- `lib/core/utils/currency_formatter.dart:9` Money is formatted with the default locale (Latin digits) while `DateFormat(locale)` at `daily_revenue_chart.dart:208` produces Arabic-Indic digits for `ar`. The result is "٢٠ أغسطس ٢٠٢٦" beside "DA 0". → Force one digit set across both.
- `lib/screens/sales/sales_day_group.dart:69` The sale number is printed twice in one row — an avatar reading `#4` and a title reading `بيع #4` — and the subtitle is string-concatenated, giving "1 العناصر" instead of a singular. → Keep one occurrence and use ICU plurals in the arb files.
- `lib/widgets/common/favorite_button.dart:57` Favourites are hardcoded `Colors.red`, the one colour the green/teal theme does not own. → `colorScheme.error` or a dedicated token.
- `lib/screens/pos/pos_screen.dart:229` The "أخرى" other-amount button floats inside the live camera preview, competing with the scan frame for the same corner. → Move it into the cart header or the panel below the camera.
- `lib/screens/products/products_screen.dart:80` Both search fields lead with an icon that renders as a filled disc with a detached dot (see `screenshots/1.jpg`, `screenshots/4.jpg`), not a magnifier. → Confirm the glyph on device and swap to the line-weight search icon; a filled disc next to a placeholder reads as a stray status dot.

## Minor

- `lib/screens/products/products_screen.dart:150` List padding is 8 all round, so the last card ends up under the floating action button. → Bottom padding ≈ 88.
- `lib/screens/products/products_screen.dart:288` Every row wears the same cube avatar even though `Product.imagePath` exists and the form can capture a photo. Three products are indistinguishable. → Show the photo when there is one, otherwise a coloured initial.
- `lib/screens/statistics/statistics_top_products.dart:17` Statistics panels are `Container` + border while every other card in the app is `Card` + elevation: two card languages. → Use `Card`.
- `lib/screens/statistics/daily_revenue_chart.dart:298` Chart labels are painted at a hardcoded `fontSize: 10`, so they ignore the system text size and sit under the 14sp floor your own `rules.md` sets. → Take the size from `textTheme.labelSmall` and `TextScaler`.
- `lib/screens/pos/cart_item_tile.dart:86` The quantity stepper is a large outlined pill that reads like a text field, holding two tiny 20px icons. → Compact stepper, no outline, or make the number tappable to type a quantity.
- `lib/screens/products/products_screen.dart:84` The app-bar favourite filter uses the same heart glyph as the per-row favourite toggle, for two unrelated meanings. → A labelled filter chip, or a distinct filter icon.

## Ask first

- `lib/screens/dashboard/dashboard_screen.dart:96` Adding POS as a nav destination (or a centred action) is the strongest fix for the till-reachability problem, but it changes navigation for every user. → Proposed: keep five destinations, replace Reporting with POS and move Statistics behind a home shortcut, or add a permanent FAB visible on all tabs. Needs your call.
- `lib/core/theme/app_colors.dart:6` Darkening the primary green touches the brand identity on every screen. → Proposed: keep #4CAF50 as the fill colour and introduce a darker `primaryText` token for money and titles. Confirm the green is the brand before I touch it.

## Waived

- `unvirtualized-list` `products_screen.dart:240`, `product_form_screen.dart:76` — horizontal and inline category chip rows; they hold a handful of items each and never grow with the catalogue.
- `gradient-text` `shimmer_loading.dart:96` — the `ShaderMask` shades placeholder blocks, not headline text; it is a loading skeleton, not gradient type.
- `status-dot` `splash_screen.dart:278` — the three dots are the splash loading indicator, not decorative status dots.

## Worth keeping

- The POS layout itself: camera on top, cart below, total pinned at the bottom with a large primary action. Thumb-reachable and correct for a till.
- Beep plus vibration on every successful scan, and the one-second cooldown that prevents the same barcode landing twice.
- RTL is handled properly end to end — directional padding, `PositionedDirectional`, `isRtl` mirrors in the chart painter.
- `context.reduceMotion` honoured in animations, shimmer and the scanner sweep.
- Loading skeletons and empty states exist at all — most apps of this size ship the happy path only.
- The unknown-barcode dialog with "add as product" pre-filled: exactly the right affordance for a shop with unlabelled goods.

## Not checked

- Performance was not profiled. No frame timings, no cold-start numbers.
- The screenshots are dated Aug 31 and the code has moved since; e.g. the statistics cards look near-black-bordered in `screenshots/3.jpg` while the code draws `outlineVariant` (light grey). Re-verify on a current build.
- Dark mode, the largest system text size, and screen-reader order were not run — the Access score is estimated from code (colours, icon-only buttons, painter text).
- The search-icon glyph above is reported from the screenshot only; I could not confirm whether it is the `Iconsax.search_normal` codepoint or a font fallback.
