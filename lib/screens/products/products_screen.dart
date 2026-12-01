import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../core/utils/page_transitions.dart';
import '../../data/models/product.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/favorite_button.dart';
import '../../widgets/common/pos_action_button.dart';
import '../../widgets/common/shimmer_loading.dart';
import 'product_form_screen.dart';
import '../../widgets/common/tajer_app_bar.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final favoritesOnly = context.select<ProductProvider, bool>(
      (provider) => provider.showFavoritesOnly,
    );
    final selectedCategoryId = context.select<ProductProvider, String?>(
      (provider) => provider.categoryFilter,
    );
    final searchQuery = context.select<ProductProvider, String>(
      (provider) => provider.searchQuery,
    );
    final hasActiveFilter =
        searchQuery.isNotEmpty || selectedCategoryId != null || favoritesOnly;

    return Scaffold(
      appBar: TajerAppBar(
        title: Text(l10n.productsTitle),
        actions: [
          IconButton(
            icon: Icon(
              favoritesOnly ? AppIcons.favorite : AppIcons.favoritesFilter,
              color: favoritesOnly
                  ? Theme.of(context).colorScheme.onPrimary
                  : null,
            ),
            tooltip: l10n.favoritesOnly,
            onPressed: context.read<ProductProvider>().toggleFavoritesOnly,
          ),
          const PosActionButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchProducts,
                prefixIcon: const Icon(AppIcons.search),
                isDense: true,
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          _CategoryChips(
            selectedCategoryId: selectedCategoryId,
            onCategorySelected: context
                .read<ProductProvider>()
                .setCategoryFilter,
          ),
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
                  onRefresh: productProvider.loadProducts,
                  child: ListView.builder(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 88),
                    itemCount:
                        products.length +
                        (productProvider.isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == products.length) {
                        return const _PageLoadingIndicator();
                      }
                      final product = products[index];
                      return _ProductListTile(
                        product: product,
                        onEdit: () => _showEditProductDialog(context, product),
                        onDuplicate: () => _duplicate(context, product.id),
                        onDelete: () => _confirmDelete(context, product.id),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddProductDialog,
        child: const Icon(AppIcons.add),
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
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProduct),
        content: Text(l10n.deleteProductConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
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

class _PageLoadingIndicator extends StatelessWidget {
  const _PageLoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;

  const _CategoryChips({
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, _) {
        final categories = categoryProvider.categories;

        return SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(l10n.allProducts),
                  selected: selectedCategoryId == null,
                  onSelected: (_) => onCategorySelected(null),
                ),
              ),
              ...categories.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category.name),
                    selected: selectedCategoryId == category.id,
                    onSelected: (_) => onCategorySelected(category.id),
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
    final theme = Theme.of(context);
    final formatCurrency = context.read<SettingsProvider>().formatCurrency;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: ListTile(
        leading: _ProductThumb(imagePath: product.imagePath),
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          formatCurrency(product.price),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FavoriteButton(
              isFavorite: product.isFavorite,
              onTap: () => _toggleFavorite(context),
            ),
            PopupMenuButton<String>(
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                PopupMenuItem(
                  value: 'duplicate',
                  child: Text(l10n.duplicateProduct),
                ),
                PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'duplicate') {
                  onDuplicate();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
            ),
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

/// Shows the product photo when there is one. Rows without a photo keep the
/// space free instead of repeating the same placeholder cube on every line.
class _ProductThumb extends StatelessWidget {
  final String? imagePath;

  const _ProductThumb({required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null || path.isEmpty) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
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
