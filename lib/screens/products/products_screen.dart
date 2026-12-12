import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/product.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/favorite_button.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../pos/pos_screen.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreIfNeeded);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _searchController.text = context.read<ProductProvider>().searchQuery;
    _initialized = true;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_loadMoreIfNeeded)
      ..dispose();
    super.dispose();
  }

  void _loadMoreIfNeeded() {
    if (_scrollController.position.extentAfter < 400) {
      context.read<ProductProvider>().loadMoreProducts();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) context.read<ProductProvider>().setSearchQuery(value);
    });
  }

  void _openPos() =>
      Navigator.push(context, workspaceRoute((_) => const PosScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final favoritesOnly = context.select<ProductProvider, bool>(
      (provider) => provider.showFavoritesOnly,
    );
    final selectedCategoryId = context.select<ProductProvider, String?>(
      (provider) => provider.categoryFilter,
    );
    final searchQuery = context.select<ProductProvider, String>(
      (provider) => provider.searchQuery,
    );
    final totalCount = context.select<ProductProvider, int>(
      (provider) => provider.totalCount,
    );
    final hasActiveFilter =
        searchQuery.isNotEmpty || selectedCategoryId != null || favoritesOnly;

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: PaperHeader(onOpenPos: _openPos),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        paperSmallCaps(context, l10n.inventory),
                        style: paperBodyStyle(
                          context,
                          size: 11,
                          weight: FontWeight.w600,
                          color: paper.muted,
                          letterSpacing: paperCapsSpacing(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.productsTitle,
                        style: paperDisplayStyle(
                          context,
                          size: 30,
                          weight: FontWeight.w600,
                          color: paper.ink,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _AddProductPill(
                    paper: paper,
                    label: l10n.addProduct,
                    onTap: _showAddProductDialog,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                style: paperBodyStyle(
                  context,
                  size: 14.5,
                  weight: FontWeight.w400,
                  color: paper.ink,
                ),
                decoration: InputDecoration(
                  hintText: l10n.searchNameOrBarcode,
                  hintStyle: paperBodyStyle(
                    context,
                    size: 14.5,
                    weight: FontWeight.w400,
                    color: paper.muted,
                  ),
                  filled: true,
                  fillColor: paper.card,
                  prefixIcon: Icon(
                    AppIcons.search,
                    size: 18,
                    color: paper.muted,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: paper.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: paper.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: paper.ink.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _CategoryChips(
              selectedCategoryId: selectedCategoryId,
              onCategorySelected: context
                  .read<ProductProvider>()
                  .setCategoryFilter,
              totalCount: totalCount,
              favoritesOnly: favoritesOnly,
              onToggleFavorites: context
                  .read<ProductProvider>()
                  .toggleFavoritesOnly,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Consumer<ProductProvider>(
                builder: (context, productProvider, _) {
                  if (productProvider.isLoading) {
                    return const ShimmerCardList();
                  }

                  final products = productProvider.products;

                  if (products.isEmpty) {
                    if (hasActiveFilter) {
                      return EmptyState(
                        icon: AppIcons.search,
                        message: searchQuery.isNotEmpty
                            ? l10n.noResults(searchQuery)
                            : l10n.noProducts,
                      );
                    }
                    return EmptyState(
                      icon: AppIcons.products,
                      message: l10n.noProducts,
                      actionLabel: l10n.addFirstProduct,
                      onAction: _showAddProductDialog,
                    );
                  }

                  return RefreshIndicator(
                    color: paper.ink,
                    backgroundColor: paper.card,
                    onRefresh: productProvider.loadProducts,
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount:
                          products.length +
                          (productProvider.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == products.length) {
                          return const _PageLoadingIndicator();
                        }
                        final product = products[index];
                        return Column(
                          children: [
                            _ProductListTile(
                              product: product,
                              onEdit: () =>
                                  _showEditProductDialog(context, product),
                              onDuplicate: () =>
                                  _duplicate(context, product.id),
                              onDelete: () =>
                                  _confirmDelete(context, product.id),
                            ),
                            if (index < products.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: paper.border,
                              ),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddProductDialog() {
    Navigator.push(context, detailRoute((_) => const ProductFormScreen()));
  }

  Future<void> _duplicate(BuildContext context, String productId) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final ok = await context.read<ProductProvider>().duplicateProduct(
      productId,
      copySuffix: l10n.copySuffix,
    );
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }

  void _showEditProductDialog(BuildContext context, Product product) {
    Navigator.push(
      context,
      detailRoute((_) => ProductFormScreen(product: product)),
    );
  }

  void _confirmDelete(BuildContext context, String productId) {
    final paper = PaperPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: paper.card,
        titleTextStyle: paperBodyStyle(
          context,
          size: 17,
          weight: FontWeight.w600,
          color: paper.ink,
        ),
        contentTextStyle: paperBodyStyle(
          context,
          size: 14.5,
          weight: FontWeight.w400,
          color: paper.muted,
        ),
        title: Text(l10n.deleteProduct),
        content: Text(l10n.deleteProductConfirm),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: paper.ink),
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.favorite,
              textStyle: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w600,
                color: AppColors.favorite,
              ),
            ),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              final ok = await context.read<ProductProvider>().deleteProduct(
                productId,
              );
              if (!ok) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.deleteFailed)),
                );
              }
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}

class _AddProductPill extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final VoidCallback onTap;

  const _AddProductPill({
    required this.paper,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: paper.ink,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.add, size: 15, color: paper.bg),
              const SizedBox(width: 6),
              Text(
                label,
                style: paperBodyStyle(
                  context,
                  size: 13.5,
                  weight: FontWeight.w600,
                  color: paper.bg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageLoadingIndicator extends StatelessWidget {
  const _PageLoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: CircularProgressIndicator(color: PaperPalette.of(context).ink),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;
  final int totalCount;
  final bool favoritesOnly;
  final VoidCallback onToggleFavorites;

  const _CategoryChips({
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.totalCount,
    required this.favoritesOnly,
    required this.onToggleFavorites,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final selectedBg = dark ? AppColors.navPillDark : AppColors.navPill;
    final selectedFg = dark ? AppColors.inkDark : AppColors.ink;

    Widget chip(String label, bool selected, VoidCallback onTap) {
      return Material(
        color: selected ? selectedBg : paper.card,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? Colors.transparent : paper.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              label,
              style: paperBodyStyle(
                context,
                size: 13.5,
                weight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected
                    ? selectedFg
                    : paper.ink.withValues(alpha: 0.82),
              ),
            ),
          ),
        ),
      );
    }

    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, _) {
        final categories = categoryProvider.categories;

        return SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: chip(
                    '${l10n.allShort} ($totalCount)',
                    selectedCategoryId == null,
                    () => onCategorySelected(null),
                  ),
                ),
              ),
              for (final category in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Center(
                    child: chip(
                      category.name,
                      selectedCategoryId == category.id,
                      () => onCategorySelected(category.id),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Material(
                    color: favoritesOnly ? selectedBg : paper.card,
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: favoritesOnly
                            ? Colors.transparent
                            : paper.border,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onToggleFavorites,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.favorite,
                              size: 14,
                              color: favoritesOnly
                                  ? selectedFg
                                  : paper.ink.withValues(alpha: 0.82),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              l10n.favoritesOnly,
                              style: paperBodyStyle(
                                context,
                                size: 13.5,
                                weight: favoritesOnly
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: favoritesOnly
                                    ? selectedFg
                                    : paper.ink.withValues(alpha: 0.82),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProductListTile extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  const _ProductListTile({
    required this.product,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    final parts = <String>[
      if (product.barcode != null && product.barcode!.isNotEmpty)
        product.barcode!,
      if (product.stockQuantity != null)
        l10n.inStockCount(product.stockQuantity!),
    ];
    final subline = parts.join(' · ');
    final hasThumb = product.imagePath != null && product.imagePath!.isNotEmpty;

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            if (hasThumb) ...[
              _ProductThumb(imagePath: product.imagePath),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: paperBodyStyle(
                      context,
                      size: 15,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  if (subline.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: paper.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              formatCurrency(product.price),
              style: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w600,
                color: paper.ink,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 36,
              height: 36,
              child: FavoriteButton(
                isFavorite: product.isFavorite,
                onTap: () => _toggleFavorite(context),
              ),
            ),
            IconButton(
              icon: Icon(Icons.more_vert, size: 20, color: paper.muted),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 36, height: 36),
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              onPressed: () => _showActionsSheet(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Row actions as a bottom sheet. A dropdown anchored to this button runs
  /// off the right edge of the screen (the button sits at the edge), so the
  /// menu was clipped to a sliver. A sheet is full-width and cannot clip.
  void _showActionsSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final titleStyle = paperBodyStyle(
      context,
      size: 15,
      weight: FontWeight.w500,
      color: paper.ink,
    );

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: paper.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.edit_outlined, size: 20, color: paper.ink),
              title: Text(l10n.edit, style: titleStyle),
              onTap: () {
                Navigator.pop(sheetContext);
                onEdit();
              },
            ),
            ListTile(
              leading: Icon(
                Icons.content_copy_outlined,
                size: 20,
                color: paper.ink,
              ),
              title: Text(l10n.duplicateProduct, style: titleStyle),
              onTap: () {
                Navigator.pop(sheetContext);
                onDuplicate();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.favorite,
              ),
              title: Text(
                l10n.delete,
                style: titleStyle.copyWith(color: AppColors.favorite),
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                onDelete();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final ok = await context.read<ProductProvider>().toggleFavorite(product.id);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailed)));
    }
  }
}

/// Shows the product photo when there is one.
class _ProductThumb extends StatelessWidget {
  final String? imagePath;

  const _ProductThumb({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null || path.isEmpty) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.file(
        File(path),
        width: 44,
        height: 44,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
      ),
    );
  }
}
