import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/models/category_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/categories_view_model.dart';

/// Modal dialog for creating or editing a Cash In / Cash Out category manually.
class CategoryFormDialog extends ConsumerStatefulWidget {
  const CategoryFormDialog({
    super.key,
    required this.type,
    this.existingCategory,
  });

  final TransactionType type;
  final CategoryModel? existingCategory;

  bool get isEditing => existingCategory != null;

  @override
  ConsumerState<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late int _selectedColor;
  bool _isSubmitting = false;
  String? _duplicateError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingCategory?.name ?? '',
    );
    _selectedColor = widget.existingCategory?.colorValue ??
        (widget.type == TransactionType.cashIn
            ? kCategoryColorPalette.first
            : kCategoryColorPalette[7]);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _duplicateError = null);
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final vm = ref.read(categoriesViewModelProvider.notifier);
    final name = _nameController.text.trim();

    setState(() => _isSubmitting = true);
    try {
      final exists = await vm.isNameTaken(
        name,
        widget.type,
        excludeId: widget.existingCategory?.id,
      );
      if (exists) {
        if (mounted) {
          setState(() {
            _duplicateError = l10n.categoryNameDuplicate;
            _isSubmitting = false;
          });
        }
        return;
      }

      if (widget.isEditing) {
        await vm.updateCategory(
          id: widget.existingCategory!.id,
          name: name,
          colorValue: _selectedColor,
        );
        if (mounted) {
          Navigator.of(context).pop(
            widget.existingCategory!.copyWith(
              name: name,
              colorValue: _selectedColor,
            ),
          );
        }
      } else {
        final created = await vm.createCategory(
          name: name,
          type: widget.type,
          colorValue: _selectedColor,
        );
        if (mounted) {
          Navigator.of(context).pop(created);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typeLabel =
        widget.type == TransactionType.cashIn ? l10n.cashIn : l10n.cashOut;

    return AlertDialog(
      title: Text(
        '${widget.isEditing ? l10n.editCategory : l10n.addCategory} ($typeLabel)',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.categoryName,
                  hintText: l10n.categoryNameHint,
                  errorText: _duplicateError,
                  prefixIcon: const Icon(Icons.label_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.categoryNameRequired;
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.colorTag,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: List<Widget>.generate(kCategoryColorPalette.length,
                    (index) {
                  final colorHex = kCategoryColorPalette[index];
                  final swatchColor = Color(colorHex);
                  final isSelected = _selectedColor == colorHex;
                  return Semantics(
                    button: true,
                    selected: isSelected,
                    excludeSemantics: true,
                    label: '${l10n.colorTag} ${index + 1}',
                    child: InkWell(
                      onTap: () => setState(() => _selectedColor = colorHex),
                      borderRadius: BorderRadius.circular(24),
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: swatchColor,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                      width: 3,
                                    )
                                  : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: foregroundForColor(swatchColor),
                                    size: 20,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}
