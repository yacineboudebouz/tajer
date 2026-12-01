# Dr. Unslopovich's treatment — POS, Products, Statistics, Sales

Follow-up to `.unslop-anything/visits/2026-12-01-1712-pos-products-stats.md`.

Verdict: The till is now reachable from every tab, tapping a heart no longer throws the list back to the top, and the money is legible — the shop reads like a tool again, not a template.

Score: 19/24 Outpatient — Task path 4 (2 → 4) · Truth 3 (1 → 3) · Native fit 3 · States 3 (2 → 3) · Access 3 (2 → 3) · Specificity 3 (2 → 3)
Performance: Not profiled. The list no longer refetches behind a skeleton on every write, which removes the largest known hitch.

## What changed, by screen

### Any screen — theme and icons
- `app_colors.dart`: `lightPrimary` is now `#2E7D32` (5.13:1 on white) instead of `#4CAF50` (2.81:1). App bars, cart total, prices and change now clear WCAG AA. `#4CAF50` survives as `lightBrand` for non-text fills.
- `app_icons.dart`: `search` → `search_normal_1` (the real magnifier; `search_normal` renders as a filled disc with a detached dot, verified by rendering both glyphs), `manualPrice` → `tag` (was a pencil), `switchCamera` → `convertshape` (was a slashed circle that read "camera off"), plus `favoritesFilter` = `heart_search`.
- `favorite_button.dart`: `Colors.red` → `AppColors.favorite` token.

### Products
- Empty state distinguishes "nothing here yet" from "nothing matches": new `noResults` string, no misleading "Add your first product" CTA under a typo'd search.
- Rows: dropped the identical cube avatar on every line; the product photo is shown when `imagePath` is set, otherwise the row is text-only. Prices use `formatCurrency` ("DA 30", not "DA 30.00").
- Tapping a favourite, editing, deleting or duplicating no longer blanks the list: `ProductProvider._runMutation` mutates `_products` in place instead of reloading page 1 under the shimmer skeleton. Scroll position survives.
- Mutations return `bool`; failures surface as a snackbar (`saveFailed`, `deleteFailed`) instead of vanishing into `_error`.
- App bar: favourites filter has a tooltip and a distinct glyph; list padding leaves room for the FAB (8 → 88 bottom).
- Removed `StaggeredEntrance` from list rows — rows that fade in as you scroll are friction, not polish.

### Product form
- `_saveProduct` is awaited, guards against double submission (`_isSaving`), and keeps the form open with a snackbar when the write fails. It used to pop immediately and report nothing.

### POS
- The "أخرى" (other amount) button moved out of the live camera preview into the cart header, where it no longer competes with the scan frame.
- Cart rows show `3 × DA 30` and the line total once, instead of the same number twice at quantity 1.
- Quantity stepper: 40px, no outline (a 48px outlined pill read as a text field).

### Navigation
- `alwaysHide` removed; the five destination labels are back. Verified they fit at 320dp in ar/en/fr.
- New `PosActionButton` in the Products, Sales and Statistics app bars, so the till is one tap from anywhere. (The home FAB could not simply be shown on every tab — Products has its own FAB.)

### Statistics
- A week with no revenue shows "No sales data" instead of three gridlines labelled "0", "0", "0".
- Weekday labels draw on alternate slots, so the seven Arabic names no longer collide on a phone.
- Chart axis labels take their size from `textTheme.labelSmall` (they were hardcoded at 10px in a `TextPainter`, ignoring text scaling) and use Latin digits to match the prices. New `Digits.toLatin` handles the mixed-numeral bug.
- KPI and top-products panels are `Card`s like the rest of the app, not hand-bordered `Container`s.

### Sales history
- Removed the duplicated sale number (`#4` avatar **and** `بيع #4` title).
- Subtitle uses a real ICU plural (`itemsCount`) instead of string concatenation, so "1 العناصر" becomes "عنصر واحد".
- Search with no hits gets the `noResults` state.

### Splash
- Static background (the gradient no longer drifts), untracked tagline, and a 96×2 progress line instead of three bouncing dots.

## Verification
- `flutter analyze`: clean.
- `flutter test`: 19 passing, including two new files — `daily_revenue_chart_test.dart` (empty week, Arabic label collision) and `navigation_bar_labels_test.dart` (labels fit at 320 and 360dp in three locales).
- Screens rendered to PNG through a throwaway harness with real fonts, providers and SQLite to inspect the products list and the zero-revenue chart. Both confirmed the fixes. (Shadows paint as solid outlines in widget tests — the black borders in those captures are a harness artifact, not the app.)

## Still open
- `SalesProvider.error` is still not rendered anywhere; only product writes surface failures.
- Statistics and Settings still lack an error state if a query fails.
- Dark mode, largest text size and screen-reader order were not run against a device.
- Performance still not profiled.
- Screenshots in `screenshots/` are from Aug 31 and now show the old green and the old icons; regenerate before publishing.
