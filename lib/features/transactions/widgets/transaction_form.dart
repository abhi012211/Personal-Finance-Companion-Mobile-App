import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../models/transaction_model.dart';
import '../../settings/providers/settings_provider.dart';

class TransactionForm extends ConsumerStatefulWidget {
  final TransactionModel? initialTransaction;
  final Function(TransactionModel) onSubmit;
  final String submitLabel;

  const TransactionForm({
    super.key,
    this.initialTransaction,
    required this.onSubmit,
    required this.submitLabel,
  });

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late String _type;
  late String _category;
  late DateTime _selectedDate;

  final List<String> _categories = [
    'Groceries', 'Transport', 'Rent', 'Entertainment', 'Food', 'Salary', 'Freelance', 'EMI', 'Bills', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    _amountController = TextEditingController(text: tx?.amount.toString() ?? '');
    _notesController = TextEditingController(text: tx?.notes ?? '');
    _type = tx?.type ?? 'expense';
    _category = tx?.categoryName ?? 'Groceries';
    _selectedDate = tx?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type Selector
          Row(
            children: [
              _buildTypeButton('expense', LucideIcons.arrowDownLeft, AppColors.error),
              const SizedBox(width: 12),
              _buildTypeButton('income', LucideIcons.arrowUpRight, AppColors.success),
            ],
          ),
          const SizedBox(height: 24),
          
          // Amount Input
          TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixText: '${settings.currencySymbol} ',
              labelText: 'Amount',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            validator: (value) => (value == null || double.tryParse(value) == null) ? 'Invalid amount' : null,
          ),
          const SizedBox(height: 20),
          
          // Category Dropdown
          DropdownButtonFormField<String>(
            value: _category,
            decoration: InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (val) => setState(() => _category = val!),
          ),
          const SizedBox(height: 20),
          
          // Date Picker
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (date != null) setState(() => _selectedDate = date);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.calendar, size: 20, color: AppColors.textSecondary),
                  const SizedBox(width: 12),
                  Text('Date: ${DateFormat('MMM dd, yyyy').format(_selectedDate)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          
          // Notes
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Notes (Optional)',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 32),
          
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(widget.submitLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeButton(String type, IconData icon, Color color) {
    final isSelected = _type == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.2) : (isDark ? AppColors.surfaceLight : AppColors.lightSurfaceSecondary),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? color : Colors.transparent, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: isSelected ? color : AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                type.toUpperCase(),
                style: TextStyle(
                  color: isSelected ? color : AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final tx = widget.initialTransaction ?? TransactionModel();
      tx
        ..amount = double.parse(_amountController.text)
        ..type = _type
        ..categoryName = _category
        ..date = _selectedDate
        ..notes = _notesController.text
        ..categoryColorValue = _type == 'income' 
            ? AppColors.success.value 
            : (_category == 'EMI' ? Colors.redAccent.value : Colors.orange.value);

      widget.onSubmit(tx);
    }
  }
}
