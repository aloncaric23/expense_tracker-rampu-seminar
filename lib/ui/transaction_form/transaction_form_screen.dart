import 'package:material_ui/material_ui.dart';

import '../../data/models/category.dart' as data;
import '../../data/models/transaction_type.dart';
import '../core/finance_format.dart';
import 'transaction_form_view_model.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({required this.createViewModel, super.key});

  final TransactionFormViewModel Function() createViewModel;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late final TransactionFormViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.createViewModel();
    _amount = TextEditingController(text: _viewModel.initialAmount);
    _description = TextEditingController(text: _viewModel.initialDescription);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _selectDate(FormFieldState<DateTime> field) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _viewModel.date,
      firstDate: TransactionFormViewModel.firstDate,
      lastDate: TransactionFormViewModel.lastDate,
    );
    if (date == null || !field.mounted) return;
    _viewModel.selectDate(date);
    field.didChange(date);
  }

  Future<void> _save() async {
    if (_viewModel.isSaving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final saved = await _viewModel.save(
      amount: _amount.text,
      description: _description.text,
    );
    if (saved && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => PopScope(
        canPop: !_viewModel.isSaving,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              _viewModel.isEditing ? 'Uredi transakciju' : 'Nova transakcija',
            ),
          ),
          body: SafeArea(
            child: FutureBuilder<List<data.Category>>(
              future: _viewModel.categories,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(
                      semanticsLabel: 'Učitavanje kategorija',
                    ),
                  );
                }
                final categories = snapshot.data;
                if (categories == null || categories.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Kategorije nisu dostupne.'),
                          OutlinedButton(
                            onPressed: _viewModel.reloadCategories,
                            child: const Text('Pokušaj ponovno'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return _buildForm(context, categories);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<data.Category> categories) {
    final theme = Theme.of(context);
    final isSaving = _viewModel.isSaving;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<TransactionType>(
                  direction: MediaQuery.textScalerOf(context).scale(14) > 22
                      ? Axis.vertical
                      : Axis.horizontal,
                  segments: const [
                    ButtonSegment(
                      value: TransactionType.expense,
                      label: Text('Rashod'),
                      icon: Icon(Icons.north_east_rounded),
                    ),
                    ButtonSegment(
                      value: TransactionType.income,
                      label: Text('Prihod'),
                      icon: Icon(Icons.south_west_rounded),
                    ),
                  ],
                  selected: {_viewModel.type},
                  onSelectionChanged: isSaving
                      ? null
                      : (types) => _viewModel.selectType(types.single),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _amount,
                  enabled: !isSaving,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Iznos',
                    suffixText: '€',
                    border: OutlineInputBorder(),
                    errorMaxLines: 3,
                  ),
                  validator: _viewModel.validateAmount,
                ),
                const SizedBox(height: 16),
                DropdownMenuFormField<data.Category>(
                  key: ValueKey(_viewModel.type),
                  label: const Text('Kategorija'),
                  initialSelection: _viewModel.selectedCategory(categories),
                  expandedInsets: EdgeInsets.zero,
                  enabled: !isSaving,
                  selectOnly: true,
                  decorationBuilder: (_, _) =>
                      const InputDecoration(errorMaxLines: 3),
                  dropdownMenuEntries: [
                    for (final category in _viewModel.categoriesForType(
                      categories,
                    ))
                      DropdownMenuEntry(value: category, label: category.name),
                  ],
                  onSelected: _viewModel.selectCategory,
                  validator: _viewModel.validateCategory,
                ),
                const SizedBox(height: 16),
                FormField<DateTime>(
                  initialValue: _viewModel.date,
                  validator: _viewModel.validateDate,
                  builder: (field) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      OutlinedButton.icon(
                        onPressed: isSaving ? null : () => _selectDate(field),
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          'Datum: ${formatTransactionDate(_viewModel.date)}',
                        ),
                        style: OutlinedButton.styleFrom(
                          alignment: AlignmentDirectional.centerStart,
                          minimumSize: const Size(0, 52),
                        ),
                      ),
                      if (field.hasError)
                        Text(
                          field.errorText!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  enabled: !isSaving,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Opis (neobavezno)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                if (_viewModel.saveFailed)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        'Spremanje nije uspjelo. Pokušaj ponovno.',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isSaving ? null : _save,
                  child: Text(isSaving ? 'Spremanje…' : 'Spremi'),
                ),
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(context, false),
                  child: const Text('Odustani'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
