# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Sell Scan** - A mobile POS (Point of Sale) application for small shops in Algeria. Built with Flutter, designed for offline-first operation with multilingual support (English, French, Arabic with RTL).

## Key Documentation

- `specs.md` - Complete feature specification document
- `rules.md` - Strict development rules to follow
- `plan.md` - Implementation plan with phases

## Commands

### Flutter Development
```bash
flutter run                    # Run the app
flutter build apk --debug      # Build debug APK
flutter build apk --release    # Build release APK
flutter analyze               # Run static analysis
flutter test                  # Run tests
```

### Code Generation
```bash
flutter gen-l10n               # Generate localization files
```

## Architecture

The app follows a clean architecture with Provider for state management:

```
lib/
├── core/          # Constants, theme, utilities
├── data/         # Models, repositories, datasources
├── l10n/         # Localization files (ARB)
├── providers/    # State management
├── screens/      # UI screens organized by feature
├── widgets/      # Reusable widgets
└── services/     # Business services
```

## Critical Rules

1. **State Management**: Use Provider only. Never use Riverpod or BLoC.
2. **Widget Structure**: Always use named widget classes, never `_buildWidget()` methods.
3. **File Limits**: Maximum 500 lines per Dart file.
4. **Type Safety**: Immutable models with `copyWith` methods, use enums over strings.
5. **Languages**: English, French, Arabic (RTL support required).
6. **Animations**: Always specify explicit durations, respect system "Reduce Motion" setting.

## Data Models

Core models to implement:
- Product, Category, Cart, CartItem
- Sale, SaleItem, ManualPriceItem, AppSettings

All models must have:
- Immutable `final` fields
- `copyWith()` method
- `Equatable` implementation
- `toJson()` / `fromJson()` for serialization

## Implementation Workflow

When implementing the plan (in `plan.md`), **stop at each phase and wait for user review** before proceeding to the next phase. Do not continue to the next phase until explicitly instructed to do so.

### Phase Completion Checklist
- Run `flutter analyze` to check for issues
- Verify all files follow rules.md
- Ensure no file exceeds 500 lines
- Confirm proper widget class structure

## Database

- SQLite via `sqflite` package
- Tables: products, categories, sales, sale_items, carts, cart_items, settings
- Support migrations for schema changes

## Implementation Workflow

**STOP at each phase for user review before proceeding to the next.**

The implementation follows phases defined in `plan.md`. After completing each phase, pause and wait for user approval before starting the next phase. Do not auto-proceed between phases.
