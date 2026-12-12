import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../data/models/category.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/category_provider.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/paper_header.dart';
import '../../widgets/common/shimmer_loading.dart';
import '../../widgets/common/tajer_app_bar.dart';

const _tints = <Color>[
  AppColors.chipMint,
  AppColors.chipPeach,
  AppColors.chipAmber,
  AppColors.chipGray,
];

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final categoryCount = context.select<CategoryProvider, int>(
      (provider) => provider.categories.length,
    );

    return Scaffold(
      backgroundColor: paper.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 20, 4),
              child: Row(
                children: [
                  const AppBackButton(),
                  const SizedBox(width: 2),
                  Text(
                    l10n.categoryTitle,
                    style: paperDisplayStyle(
                      context,
                      size: 24,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    l10n.aislesCount(categoryCount),
                    style: paperBodyStyle(
                      context,
                      size: 12.5,
                      weight: FontWeight.w400,
                      color: paper.muted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Consumer<CategoryProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const ShimmerCardList(itemCount: 4);
                  }

                  if (provider.categories.isEmpty) {
                    return EmptyState(
                      icon: AppIcons.category,
                      message: l10n.noCategories,
                      actionLabel: l10n.addCategory,
                      onAction: () => _showCategoryDialog(context, provider),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: provider.categories.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, thickness: 1, color: paper.border),
                    itemBuilder: (context, index) {
                      final category = provider.categories[index];
                      return _CategoryTile(
                        category: category,
                        productCount: provider.productCountFor(category.id),
                        tint: _tints[index % _tints.length],
                        onEdit: () => _showCategoryDialog(
                          context,
                          provider,
                          category: category,
                        ),
                        onDelete: () =>
                            _confirmDelete(context, provider, category),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _NewCategoryBar(
        paper: paper,
        label: l10n.newCategory,
        onTap: () =>
            _showCategoryDialog(context, context.read<CategoryProvider>()),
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
    final paper = PaperPalette.of(context);

    showDialog<void>(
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
        title: Text(l10n.deleteCategory),
        content: Text(l10n.deleteCategoryConfirm),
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
  final int productCount;
  final Color tint;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryTile({
    required this.category,
    required this.productCount,
    required this.tint,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final initial = category.name.isNotEmpty
        ? category.name[0].toUpperCase()
        : '?';

    return InkWell(
      onTap: onEdit,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Center(
                child: Text(
                  initial,
                  style: paperDisplayStyle(
                    context,
                    size: 19,
                    weight: FontWeight.w600,
                    color: paper.ink,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: paperBodyStyle(
                      context,
                      size: 16,
                      weight: FontWeight.w600,
                      color: paper.ink,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.productsCount(productCount),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: paper.muted,
                    ),
                  ),
                ],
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

  /// Row actions as a bottom sheet (a dropdown anchored to this button runs
  /// off the right edge of the screen).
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
}

class _NewCategoryBar extends StatelessWidget {
  final PaperPalette paper;
  final String label;
  final VoidCallback onTap;

  const _NewCategoryBar({
    required this.paper,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: paper.bg,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: Material(
            color: paper.ink,
            borderRadius: BorderRadius.circular(999),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 52,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.add, size: 17, color: paper.bg),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: paperBodyStyle(
                        context,
                        size: 15,
                        weight: FontWeight.w600,
                        color: paper.bg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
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

  InputDecoration _fieldDecoration(PaperPalette paper, {String? hintText}) {
    final error = Theme.of(context).colorScheme.error;
    OutlineInputBorder borderOf(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hintText,
      hintStyle: paperBodyStyle(
        context,
        size: 14.5,
        weight: FontWeight.w400,
        color: paper.muted,
      ),
      filled: true,
      fillColor: paper.bg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: borderOf(paper.border),
      enabledBorder: borderOf(paper.border),
      focusedBorder: borderOf(paper.ink.withValues(alpha: 0.35)),
      errorBorder: borderOf(error),
      focusedErrorBorder: borderOf(error),
    );
  }

  Widget _fieldLabel(PaperPalette paper, String text) {
    return Text(
      paperSmallCaps(context, text),
      style: paperBodyStyle(
        context,
        size: 11,
        weight: FontWeight.w600,
        color: paper.muted,
        letterSpacing: paperCapsSpacing(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);

    return AlertDialog(
      backgroundColor: paper.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      titleTextStyle: paperDisplayStyle(
        context,
        size: 21,
        weight: FontWeight.w600,
        color: paper.ink,
      ),
      title: Text(_isEditing ? l10n.editCategory : l10n.addCategory),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _fieldLabel(paper, l10n.categoryName),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              style: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w400,
                color: paper.ink,
              ),
              decoration: _fieldDecoration(paper),
              autofocus: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.requiredField;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _fieldLabel(paper, l10n.description),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              style: paperBodyStyle(
                context,
                size: 15,
                weight: FontWeight.w400,
                color: paper.ink,
              ),
              decoration: _fieldDecoration(
                paper,
                hintText: l10n.descriptionHint,
              ),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: paper.ink),
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: paper.ink,
            foregroundColor: paper.bg,
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            textStyle: paperBodyStyle(
              context,
              size: 14,
              weight: FontWeight.w600,
              color: paper.bg,
            ),
          ),
          onPressed: _save,
          child: Text(l10n.save),
        ),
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
