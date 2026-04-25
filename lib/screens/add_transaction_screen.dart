import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/category.dart' as cat;
import '../database/db_helper.dart';
import '../utils/currency_formatter.dart';

class AddTransactionScreen extends StatefulWidget {
  final int headerId;
  final FinanceTransaction? transaction;

  const AddTransactionScreen({super.key, required this.headerId, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  TransactionType _type = TransactionType.expense;
  String? _category;
  DateTime _selectedDate = DateTime.now();
  List<cat.Category> _currentCategories = [];
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.transaction != null) {
      _titleController.text = widget.transaction!.title;
      _amountController.text = CurrencyInputFormatter.formatForInput(widget.transaction!.amount);
      _noteController.text = widget.transaction!.note ?? '';
      _type = widget.transaction!.type;
      _category = widget.transaction!.category;
      _selectedDate = widget.transaction!.date;
    }
  }

  Future<void> _loadCategories() async {
    final catType = _type == TransactionType.expense
        ? cat.CategoryType.expense
        : cat.CategoryType.income;
    final categories = await DBHelper.instance.getCategoriesByType(catType);
    setState(() {
      _currentCategories = categories;
      _isLoadingCategories = false;
      // Set kategori pertama jika belum ada
      if (_category == null && categories.isNotEmpty) {
        _category = categories[0].name;
      }
    });
  }

  void _onTypeChanged(TransactionType newType) async {
    setState(() {
      _type = newType;
      _isLoadingCategories = true;
      _category = null;
    });
    await _loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'Tambah Transaksi' : 'Edit Transaksi'),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.expense, label: Text('Pengeluaran'), icon: Icon(Icons.remove)),
                ButtonSegment(value: TransactionType.income, label: Text('Pemasukan'), icon: Icon(Icons.add)),
              ],
              selected: {_type},
              onSelectionChanged: (Set<TransactionType> newSelection) {
                _onTypeChanged(newSelection.first);
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
              validator: (v) => v!.isEmpty ? 'Judul harus diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Jumlah (Rp)',
                border: OutlineInputBorder(),
                prefixText: 'Rp ',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [CurrencyInputFormatter()],
              validator: (v) {
                if (v == null || v.isEmpty) return 'Jumlah harus diisi';
                final parsed = CurrencyInputFormatter.parseFormattedValue(v);
                if (parsed <= 0) return 'Jumlah harus lebih dari 0';
                return null;
              },
            ),
            const SizedBox(height: 16),
            _isLoadingCategories
                ? const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : DropdownButtonFormField<String>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
                    items: _currentCategories
                        .map((c) => DropdownMenuItem(value: c.name, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _category = v),
                    validator: (v) => v == null ? 'Pilih kategori' : null,
                  ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Tanggal'),
              subtitle: Text(DateFormat('dd MMMM yyyy').format(_selectedDate)),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) setState(() => _selectedDate = date);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Catatan (Opsional)', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saveTransaction,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(widget.transaction == null ? 'Simpan' : 'Update', style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  void _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = CurrencyInputFormatter.parseFormattedValue(_amountController.text);

    final transaction = FinanceTransaction(
      id: widget.transaction?.id,
      headerId: widget.headerId,
      title: _titleController.text,
      amount: amount,
      type: _type,
      category: _category!,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      date: _selectedDate,
    );

    if (widget.transaction == null) {
      await DBHelper.instance.insertTransaction(transaction);
    } else {
      await DBHelper.instance.updateTransaction(transaction);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
