import 'package:flutter/material.dart';
import 'package:walleto/main.dart';
import 'package:walleto/models/expense.dart';
import 'package:walleto/utils/constants.dart';
import 'package:walleto/utils/date_utils.dart';
import 'package:walleto/utils/validators.dart';

/// Form used for both creating and editing a single expense document.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  static const routeName = '/add-expense';

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _selectedCategory = ExpenseCategories.values.first;
  DateTime _selectedDate = DateTime.now();
  Expense? _editingExpense;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Expense) {
      _editingExpense = args;
      _titleController.text = args.title;
      _amountController.text = args.amount.toStringAsFixed(2);
      _noteController.text = args.note ?? '';
      _selectedCategory = args.category;
      _selectedDate = args.date;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _save() async {
    // Step 1: Validate form
    if (!_formKey.currentState!.validate()) return;

    // Step 2: Fetch user id
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("User not logged in")));
      return;
    }

    // Step 3: Build expense object
    final expense = Expense(
      id: _editingExpense?.id ?? '',
      title: _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
      category: _selectedCategory,
      date: _selectedDate,
      note:
          _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
    );

    // Step 4: Convert to map & add user_id
    final expenseMap = expense.toSupabaseMap();
    expenseMap["user_id"] = userId;

    // Step 5: Insert with error handling
    try {
      await supabase.from("expenses").insert(expenseMap);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Expense saved successfully!")));

      Navigator.of(context).pop(true);
    } catch (e) {
      print("Supabase Insert Error: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to save expense: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingExpense != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit expense' : 'Add expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => Validators.notEmpty(value, 'Title'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator:
                    (value) => Validators.positiveNumber(value, 'Amount'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items:
                    ExpenseCategories.values
                        .map(
                          (category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                onChanged:
                    (value) => setState(
                      () => _selectedCategory = value ?? _selectedCategory,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date'),
                subtitle: Text(AppDateUtils.formatDay(_selectedDate)),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Select date'),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(isEditing ? 'Update expense' : 'Add expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
