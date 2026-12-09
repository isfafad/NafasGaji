import 'package:flutter/material.dart';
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

    return AlertDialog(
      title: Text(widget.isEditing ? l10n.editAccount : l10n.addAccount),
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
                textInputAction: widget.isEditing
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.accountName,
                  hintText: l10n.accountNameHint,
                  errorText: _duplicateError,
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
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
                const SizedBox(height: 12),
                TextFormField(
                  controller: _initialBalanceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [RupiahInputFormatter()],
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: l10n.initialBalanceOptional,
                    hintText: l10n.amountHint,
                    helperText: l10n.initialBalanceHelper,
                    helperMaxLines: 2,
                    prefixText: 'Rp.',
                  ),
                  onFieldSubmitted: (_) => _submit(),
                ),
              ],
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
