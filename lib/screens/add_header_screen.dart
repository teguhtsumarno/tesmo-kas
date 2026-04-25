import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_header.dart';
import '../utils/currency_formatter.dart';

class AddHeaderScreen extends StatefulWidget {
  final TransactionHeader? header;

  const AddHeaderScreen({super.key, this.header});

  @override
  State<AddHeaderScreen> createState() => _AddHeaderScreenState();
}

class _AddHeaderScreenState extends State<AddHeaderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _initialBalanceController = TextEditingController();

  bool get _isEdit => widget.header != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _nameController.text = widget.header!.name;
      _descController.text = widget.header!.description ?? '';
      // Saldo awal tidak bisa diubah saat edit
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Buku Kas' : 'Buku Kas Baru'),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet,
                    size: 44, color: Colors.blue),
              ),
            ),
            const SizedBox(height: 28),

            // Nama buku kas
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Buku Kas',
                hintText: 'Contoh: Kas Harian, Kas Proyek A',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book_outlined),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Nama harus diisi' : null,
            ),
            const SizedBox(height: 16),

            // Deskripsi
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi (Opsional)',
                hintText: 'Contoh: Pengeluaran operasional bulan ini',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_outlined),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),

            // Saldo awal — hanya tampil saat buat baru
            if (!_isEdit) ...[
              TextFormField(
                controller: _initialBalanceController,
                decoration: const InputDecoration(
                  labelText: 'Saldo Awal',
                  hintText: '0',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.account_balance_outlined),
                  prefixText: 'Rp ',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: false),
                inputFormatters: [CurrencyInputFormatter()],
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null; // boleh kosong = 0
                  final parsed = CurrencyInputFormatter.parseFormattedValue(v);
                  if (parsed < 0) return 'Saldo tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  'Saldo awal adalah uang yang sudah ada sebelum pencatatan dimulai.',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ),
            ],

            // Info saldo awal saat edit (read-only)
            if (_isEdit) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Theme.of(context).primaryColor, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Saldo awal: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 2).format(widget.header!.initialBalance)}',
                        style: TextStyle(fontSize: 13, color: Theme.of(context).primaryColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(_isEdit ? 'Simpan Perubahan' : 'Buat Buku Kas',
                  style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final initialBalance = _isEdit 
        ? widget.header!.initialBalance 
        : CurrencyInputFormatter.parseFormattedValue(_initialBalanceController.text);

    final header = TransactionHeader(
      id: widget.header?.id,
      name: _nameController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      initialBalance: initialBalance,
      createdAt: widget.header?.createdAt ?? DateTime.now(),
    );

    if (!_isEdit) {
      await DBHelper.instance.insertHeader(header);
    } else {
      await DBHelper.instance.updateHeader(header);
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _initialBalanceController.dispose();
    super.dispose();
  }
}
