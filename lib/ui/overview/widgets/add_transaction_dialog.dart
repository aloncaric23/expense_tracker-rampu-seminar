import 'package:material_ui/material_ui.dart';

import '../../../data/models/category.dart' as data;
import '../../../data/models/transaction_type.dart';
import '../overview_view_model.dart';

class AddTransactionDialog extends StatefulWidget {
  const AddTransactionDialog({
    required this.viewModel,
    required this.categories,
    super.key,
  });

  final OverviewViewModel viewModel;
  final List<data.Category> categories;

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  data.Category? _category;
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.viewModel.addTransaction(
        category: _category!,
        amount: _amount.text,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: const Text('Dodaj transakciju'),
        scrollable: true,
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownMenuFormField<data.Category>(
                label: const Text('Kategorija'),
                expandedInsets: EdgeInsets.zero,
                enabled: !_saving,
                dropdownMenuEntries: [
                  for (final category in widget.categories)
                    DropdownMenuEntry(
                      value: category,
                      label:
                          '${category.name} · ${category.type == TransactionType.income ? 'Prihod' : 'Rashod'}',
                    ),
                ],
                onSelected: (category) => _category = category,
                validator: (category) =>
                    category == null ? 'Odaberi kategoriju.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Iznos',
                  suffixText: '€',
                  border: OutlineInputBorder(),
                  errorMaxLines: 3,
                ),
                validator: (value) =>
                    widget.viewModel.isValidAmount(value ?? '') ? null : 'Unesi pozitivan iznos s najviše dvije decimale i do devet znamenki prije zareza.',
              ),
              const SizedBox(height: 12),
              const Text('Datum transakcije je danas.'),
              if (_saveFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      'Spremanje nije uspjelo. Pokušaj ponovno.',
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Odustani'),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Spremanje…' : 'Spremi'),
          ),
        ],
      ),
    );
  }
}
