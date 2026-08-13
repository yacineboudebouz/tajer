# Flutter Sell Scan - Development Rules

## State Management

- **Use Provider** exclusively for state management
- No Riverpod, BLoC, or other state management libraries
- Keep providers focused and single-purpose
- Use `ChangeNotifier` for mutable state
- Use `ProxyProvider` for dependent providers
- Never use `context.read()` inside `build()` methods - use `Consumer` or `Selector` widgets instead

## File Structure & Organization

### Maximum Lines Per File
- **Never exceed 500 lines** per Dart file
- If a file approaches 400 lines, refactor into smaller components
- Extract widgets into separate files when they exceed 50 lines
- Use composable widgets to break down complex UI

### Widget Structure
- **Always use named widget classes** - never inline widgets in `build()` methods
- **Never use `_buildWidget()` methods** - create separate widget classes instead
- Each widget should have a single responsibility
- Extract repeated UI patterns into reusable widget classes
- Use `const` constructors wherever possible

### Example (DO THIS):
```dart
// product_card.dart
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(product.name),
        trailing: Text('${product.price} DA'),
        onTap: onTap,
      ),
    );
  }
}
```

### Example (NEVER DO THIS):
```dart
// BAD - using _buildWidget
class BadExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        _buildList(),
        _buildFooter(),
      ],
    );
  }

  Widget _buildHeader() => Text('Header'); // BAD
  Widget _buildList() => Text('List'); // BAD
  Widget _buildFooter() => Text('Footer'); // BAD
}
```

## Language & Localization

### Supported Languages
- **English (en)** - Default
- **French (fr)**
- **Arabic (ar)** - RTL support required

### Localization Rules
- Use `flutter_localizations` package
- Store translations in `lib/l10n/` directory
- Use ARB files for translations: `app_en.arb`, `app_fr.arb`, `app_ar.arb`
- Use `intl` package for formatting dates, numbers, and currencies
- **Always wrap Arabic text** with `Directionality` widget when needed
- Use `MediaQuery.of(context).textScaleFactor` for accessibility
- Test all UI in RTL mode for Arabic

### Currency Display
- Default currency: **DA (Algerian Dinar)**
- Support currency symbol placement (before/after amount)
- Use locale-aware number formatting

## Type Safety & Models

### Model Classes
- Use **immutable model classes** with `final` fields
- Always create proper types - no `Map<String, dynamic>` for internal models
- Use `freezed` or manual `copyWith` methods for immutable updates
- Implement `==` and `hashCode` for value equality
- Use `toJson()` and `fromJson()` for serialization

### Example (DO THIS):
```dart
class Product extends Equatable {
  final String id;
  final String name;
  final double price;
  final String? barcode;
  final String? description;
  final String categoryId;
  final int? stockQuantity;
  final String? imagePath;
  final bool isFavorite;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.barcode,
    this.description,
    required this.categoryId,
    this.stockQuantity,
    this.imagePath,
    this.isFavorite = false,
  });

  Product copyWith({
    String? id,
    String? name,
    double? price,
    String? barcode,
    String? description,
    String? categoryId,
    int? stockQuantity,
    String? imagePath,
    bool? isFavorite,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      barcode: barcode ?? this.barcode,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [id, name, price, barcode, description, categoryId, stockQuantity, imagePath, isFavorite];
}
```

### Enums Over Strings
- Use **enums** instead of string constants for type safety
- Use enum with associated values when needed

```dart
enum ProductSortType {
  name,
  priceAsc,
  priceDesc,
  recentlyAdded,
}

enum CartStatus {
  active,
  completed,
  cancelled,
}
```

## UI/UX Design Principles

### No "AI Slop" UI
- **Never use generic AI-generated designs**
- Follow platform conventions (Material Design 3)
- Use consistent spacing (8dp grid system)
- Choose professional color palettes - avoid default primary colors
- Use system fonts or proven readable fonts
- Maintain visual hierarchy with proper typography scale

### Design Guidelines
- **Minimum touch target**: 48x48dp
- **Font sizes**: Minimum 14sp for body text, 16sp+ for primary content
- **Spacing**: 8dp base unit (8, 16, 24, 32, 48)
- **Border radius**: Consistent 8-12dp for cards, 8dp for buttons
- **Elevation**: Subtle shadows (2-4dp for cards, 8dp for modals)

### Color Scheme
- Use **Material 3** color system with custom seed color
- Choose a professional, calming color palette suitable for retail
- Support both light and dark themes
- Ensure sufficient contrast ratios (WCAG AA minimum)

### Typography
- Use **Roboto** or system default font
- Establish clear type scale:
  - Display: 32-48sp (totals, prices)
  - Headline: 24-28sp (screen titles)
  - Title: 20sp (section headers)
  - Body: 16sp (content)
  - Label: 14sp (buttons, captions)

## Animations

### Performance Guidelines
- Use `AnimatedContainer`, `AnimatedOpacity`, `AnimatedPositioned` for simple animations
- Use `AnimatedBuilder` with `AnimationController` for complex animations
- Keep animations under 300ms for UI interactions
- Use `Curves.easeOutCubic` for most animations

### Animation Patterns
```dart
// Page transitions
PageRouteBuilder(
  pageBuilder: (context, animation, secondaryAnimation) => NextScreen(),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    return FadeTransition(opacity: animation, child: child);
  },
);

// List item animations
AnimatedList(
  initialItemCount: items.length,
  itemBuilder: (context, index, animation) {
    return SlideTransition(
      position: animation.drive(
        Tween(begin: Offset(1, 0), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: items[index],
    );
  },
);

// Micro-interactions
IconButton(
  icon: AnimatedSwitcher(
    duration: Duration(milliseconds: 200),
    child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
  ),
)
```

### Animation Rules
- **Never use `AnimatedSwitcher` without a duration** - always specify explicit duration
- Use `RepaintBoundary` around animated widgets to optimize performance
- Disable animations when `Reduce Motion` is enabled in system settings
- Use `Hero` animations for screen transitions with shared elements

## Best Practices

### Code Quality
- Use `const` constructors everywhere possible
- Use `late` sparingly - prefer constructor initialization
- Avoid `dynamic` - use proper types
- Use `typedef` for complex function signatures
- Keep functions under 20 lines when possible
- Extract magic numbers into named constants

### Null Safety
- Use nullable types (`?`) only when truly needed
- Use null-aware operators (`?.`, `??`, `?...`)
- Avoid `!` operator - use proper null checking instead
- Use `late` for deferred initialization when appropriate

### Performance
- Use `const` widgets in lists to prevent rebuilds
- Use `ListView.builder` for long lists
- Use `RepaintBoundary` for complex custom widgets
- Use `AutomaticKeepAliveClientMixin` for tab views
- Lazy load images and heavy resources

### Error Handling
- Use `try-catch` for async operations
- Provide meaningful error messages to users
- Never leave `catch` blocks empty
- Use `FutureBuilder` and `StreamBuilder` for async UI

## Data Storage

### Local Database
- Use **SQLite** with `sqflite` for local storage
- Create database migrations for schema changes
- Use transactions for batch operations
- Index frequently queried columns

### Data Backup
- Export to JSON format
- Support import/merge operations
- Validate data integrity on import

## Testing

### Unit Tests
- Test all business logic and providers
- Use `ProviderScope` for testing providers
- Mock external dependencies

### Widget Tests
- Test widget rendering with various states
- Test user interactions
- Test localization rendering

## File Naming Conventions

- **Classes**: `PascalCase` (e.g., `ProductCard`, `CartProvider`)
- **Files**: `snake_case` (e.g., `product_card.dart`, `cart_provider.dart`)
- **Constants**: `kCamelCase` with `k` prefix (e.g., `kDefaultCurrency`)
- **Enums**: `PascalCase` values (e.g., `CartStatus.active`)

## Directory Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── theme/
│   ├── utils/
│   └── extensions/
├── data/
│   ├── models/
│   ├── repositories/
│   └── datasources/
├── l10n/
│   ├── app_en.arb
│   ├── app_fr.arb
│   └── app_ar.arb
├── providers/
├── screens/
│   ├── dashboard/
│   ├── pos/
│   ├── products/
│   ├── sales/
│   ├── statistics/
│   └── settings/
├── widgets/
│   ├── common/
│   └── specific/
└── services/
```

## Code Review Checklist

Before submitting code, verify:
- [ ] No file exceeds 500 lines
- [ ] No `_buildWidget()` methods exist
- [ ] All widgets are named classes
- [ ] Models are immutable with `copyWith`
- [ ] Enums used instead of string constants
- [ ] Animations use explicit durations
- [ ] RTL support for Arabic
- [ ] Provider used for state management
- [ ] No AI-generated generic UI patterns

---

**Following these rules ensures a clean, maintainable, and professional Flutter application.**
