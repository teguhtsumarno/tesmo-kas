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
  List<FinanceTransaction> _filteredTransactions = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final transactions =
        await DBHelper.instance.getTransactionsByHeader(widget.headerId);
    setState(() {
      _transactions = transactions;
      _filteredTransactions = transactions;
      _isLoading = false;
    });
  }

  void _filterTransactions(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredTransactions = _transactions;
      } else {
        _filteredTransactions = _transactions.where((transaction) {
          final titleLower = transaction.title.toLowerCase();
          final categoryLower = transaction.category.toLowerCase();
          final noteLower = (transaction.note ?? '').toLowerCase();
          final queryLower = query.toLowerCase();
          return titleLower.contains(queryLower) ||
              categoryLower.contains(queryLower) ||
              noteLower.contains(queryLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Cari transaksi...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: _filterTransactions,
              )
            : const Text('Riwayat Transaksi'),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _filterTransactions('');
                }
              });
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredTransactions.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  itemCount: _filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = _filteredTransactions[index];
                    return TransactionCard(
                      transaction: transaction,
                      onDelete: () => _deleteTransaction(transaction.id!),
                      onTap: () => _editTransaction(transaction),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    if (_isSearching && _searchController.text.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Tidak ada hasil',
                style: TextStyle(fontSize: 18, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Text('Coba kata kunci lain',
                style: TextStyle(fontSize: 13, color: Colors.grey[400])),
          ],
        ),
      );
    }
    
    return const Center(child: Text('Belum ada transaksi'));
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
