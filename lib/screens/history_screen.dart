import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';

class HistoryScreen extends StatefulWidget {
  final int headerId;

  const HistoryScreen({super.key, required this.headerId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<FinanceTransaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions =
        await DBHelper.instance.getTransactionsByHeader(widget.headerId);
    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _transactions.isEmpty
              ? const Center(child: Text('Belum ada transaksi'))
              : ListView.builder(
                  itemCount: _transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = _transactions[index];
                    return TransactionCard(
                      transaction: transaction,
                      onDelete: () => _deleteTransaction(transaction.id!),
                      onTap: () => _editTransaction(transaction),
                    );
                  },
                ),
    );
  }

  Future<void> _deleteTransaction(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Transaksi'),
        content: const Text('Yakin ingin menghapus transaksi ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (confirm == true) {
      await DBHelper.instance.deleteTransaction(id);
      _loadTransactions();
    }
  }

  Future<void> _editTransaction(FinanceTransaction transaction) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AddTransactionScreen(
              headerId: widget.headerId, transaction: transaction)),
    );
    if (result == true) _loadTransactions();
  }
}
