import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_icons.dart';
import '../../data/models/category.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/staggered_entrance.dart';
import '../../widgets/common/tajer_app_bar.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: TajerAppBar(title: Text(l10n.categoryTitle)),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const ShimmerCardList(itemCount: 4);

          if (provider.categories.isEmpty) {
            return EmptyState(
              icon: AppIcons.category,
              message: l10n.noCategories,
              actionLabel: l10n.addCategory,
              onAction: () => _showCategoryDialog(context, provider),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: provider.categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final category = provider.categories[index];
              return StaggeredEntrance(
                index: index,
                child: _CategoryTile(
                  category: category,
                  onEdit: () =>
                      _showCategoryDialog(context, provider, category: category),
                  onDelete: () => _confirmDelete(context, provider, category),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            _showCategoryDialog(context, context.read<CategoryProvider>()),
        child: const Icon(AppIcons.add),
      ),
    );
  }

  void _showCategoryDialog(
    BuildContext context,
    CategoryProvider provider, {
    Category? category,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) =>
          _CategoryFormDialog(category: category, provider: provider),
    );
  }

  void _confirmDelete(
    BuildContext context,
    CategoryProvider provider,
    Category category,
  ) {
    final l10n = AppLocalizations.of(context)!;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteCategory),
        content: Text(l10n.deleteCategoryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              provider.deleteCategory(category.id);
              Navigator.pop(context);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryTile({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            category.name.isNotEmpty ? category.name[0].toUpperCase() : '?',
          ),
        ),
        title: Text(category.name),
        subtitle:
            category.description != null && category.description!.isNotEmpty
            ? Text(
                category.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        trailing: PopupMenuButton<String>(
          itemBuilder: (_) => [
            PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
            PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
          ],
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
        ),
      ),
    );
  }
}

class _CategoryFormDialog extends StatefulWidget {
  final Category? category;
  final CategoryProvider provider;

  const _CategoryFormDialog({required this.provider, this.category});

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.category?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(_isEditing ? l10n.editCategory : l10n.addCategory),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.categoryName),
              autofocus: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.requiredField;
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(
                labelText: l10n.description,
                hintText: l10n.descriptionHint,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.save)),
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim().isEmpty
        ? null
        : _descriptionController.text.trim();

    if (_isEditing) {
      widget.provider.updateCategory(
        widget.category!.copyWith(name: name, description: description),
      );
    } else {
      widget.provider.addCategory(name, description: description);
    }

    Navigator.pop(context);
  }
}
