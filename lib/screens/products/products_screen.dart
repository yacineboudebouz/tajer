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
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/staggered_entrance.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryId;
  bool _showFavoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productsTitle),
        actions: [
          IconButton(
            icon: Icon(
              AppIcons.favorite,
            ),
            onPressed: () {
              setState(() {
                _showFavoritesOnly = !_showFavoritesOnly;
              });
            },
          ),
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
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          _CategoryChips(
            selectedCategoryId: _selectedCategoryId,
            onCategorySelected: (id) {
              setState(() {
                _selectedCategoryId = id;
              });
            },
          ),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, productProvider, _) {
                if (productProvider.isLoading) {
                  return const ShimmerCardList();
                }

                var products = productProvider.products;

                if (_searchQuery.isNotEmpty) {
                  products = products
                      .where(
                        (p) => p.name.toLowerCase().contains(
                          _searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                }

                if (_selectedCategoryId != null) {
                  products = products
                      .where((p) => p.categoryId == _selectedCategoryId)
                      .toList();
                }

                if (_showFavoritesOnly) {
                  products = products.where((p) => p.isFavorite).toList();
                }

                if (products.isEmpty) {
                  return EmptyState(
                    icon: AppIcons.products,
                    message: l10n.noProducts,
                    actionLabel: l10n.addFirstProduct,
                    onAction: _showAddProductDialog,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return StaggeredEntrance(
                      index: index,
                      child: _ProductListTile(
                        product: product,
                        onEdit: () => _showEditProductDialog(context, product),
                        onDuplicate: () =>
                            productProvider.duplicateProduct(product.id),
                        onDelete: () => _confirmDelete(context, product.id),
                      ),
                    );
                  },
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
    Navigator.push(
      context,
      fadeSlideRoute((_) => const ProductFormScreen()),
    );
  }

  void _showEditProductDialog(BuildContext context, Product product) {
    Navigator.push(
      context,
      fadeSlideRoute((_) => ProductFormScreen(product: product)),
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
            onPressed: () {
              context.read<ProductProvider>().deleteProduct(productId);
              Navigator.pop(context);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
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
    final currencySymbol =
        context.read<SettingsProvider>().settings.currencySymbol;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(
            product.isFavorite ? AppIcons.favorite : AppIcons.products,
          ),
        ),
        title: Text(product.name),
        subtitle: Text('$currencySymbol ${product.price.toStringAsFixed(2)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FavoriteButton(
              isFavorite: product.isFavorite,
              onTap: () {
                context.read<ProductProvider>().toggleFavorite(product.id);
              },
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
}
