import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_formatter.dart';
import '../../../../domain/models/account_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/accounts_view_model.dart';

/// Modal dialog for creating a new account (with optional Initial Balance) or
/// renaming an existing account.
class AccountFormDialog extends ConsumerStatefulWidget {
  const AccountFormDialog({
    super.key,
    this.existingAccount,
  });

  final AccountModel? existingAccount;

  bool get isEditing => existingAccount != null;

  @override
  ConsumerState<AccountFormDialog> createState() => _AccountFormDialogState();
}

class _AccountFormDialogState extends ConsumerState<AccountFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final TextEditingController _initialBalanceController =
      TextEditingController();

  bool _isSubmitting = false;
  String? _duplicateError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingAccount?.name ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _duplicateError = null);
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context)!;
    final vm = ref.read(activeAccountViewModelProvider.notifier);
    final name = _nameController.text.trim();

    setState(() => _isSubmitting = true);
    try {
      final exists = await vm.isNameTaken(
        name,
        excludeId: widget.existingAccount?.id,
      );
      if (exists) {
        if (mounted) {
          setState(() {
            _duplicateError = l10n.accountNameDuplicate;
            _isSubmitting = false;
          });
        }
        return;
      }

      if (widget.isEditing) {
        await vm.updateAccount(
          id: widget.existingAccount!.id,
          name: name,
        );
      } else {
        final initialBalance =
            CurrencyFormatter.parseRupiah(_initialBalanceController.text) ?? 0;
        await vm.createAccount(
          name: name,
          initialBalance: initialBalance,
          initialBalanceNote: l10n.initialBalanceNote,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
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
    final theme = Theme.of(context);

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
      contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
      actionsPadding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.account_balance_wallet_rounded,
              size: 20,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.isEditing ? l10n.editAccount : l10n.addAccount,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  inputFormatters: [LengthLimitingTextInputFormatter(50)],
                  textCapitalization: TextCapitalization.words,
                  textInputAction: widget.isEditing
                      ? TextInputAction.done
                      : TextInputAction.next,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    isDense: false,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    labelText: l10n.accountName,
                    labelStyle: const TextStyle(fontSize: 14),
                    hintText: l10n.accountNameHint,
                    hintStyle: const TextStyle(fontSize: 14),
                    errorText: _duplicateError,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.accountNameRequired;
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) {
                    if (widget.isEditing) _submit();
                  },
                ),
                if (!widget.isEditing) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _initialBalanceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [RupiahInputFormatter()],
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      isDense: false,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      labelText: l10n.initialBalanceOptional,
                      labelStyle: const TextStyle(fontSize: 14),
                      hintText: l10n.amountHint,
                      hintStyle: const TextStyle(fontSize: 14),
                      helperText: l10n.initialBalanceHelper,
                      helperStyle: TextStyle(
                        fontSize: 12.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      helperMaxLines: 2,
                      prefixText: 'Rp.',
                      prefixStyle: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    onFieldSubmitted: (_) => _submit(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(72, 42),
            textStyle: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(96, 42),
            textStyle: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
            ),
          ),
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
