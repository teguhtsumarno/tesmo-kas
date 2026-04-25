import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../models/transaction_header.dart';
import '../database/db_helper.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  final TransactionHeader header;

  const HomeScreen({super.key, required this.header});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<FinanceTransaction> _transactions = [];
  List<FinanceTransaction> _filteredTransactions = [];
  Map<String, double> _summary = {'income': 0, 'expense': 0, 'balance': 0};
  DateTime _selectedMonth = DateTime.now();
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final transactions = await DBHelper.instance.getTransactionsByHeaderAndMonth(
      widget.header.id!,
      _selectedMonth.year,
      _selectedMonth.month,
    );
    final summary = await DBHelper.instance.getSummaryByHeaderAndMonth(
      widget.header.id!,
      _selectedMonth.year,
      _selectedMonth.month,
    );
    setState(() {
      _transactions = transactions;
      _filteredTransactions = transactions;
      _summary = summary;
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
    final formatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 2);

    return Scaffold(
      backgroundColor: Colors.grey[100],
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
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.header.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                  if (widget.header.description != null &&
                      widget.header.description!.isNotEmpty)
                    Text(widget.header.description!,
                        style: const TextStyle(fontSize: 11, color: Colors.white70)),
                ],
              ),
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
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          HistoryScreen(headerId: widget.header.id!)));
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                children: [
                  if (!_isSearching) _buildMonthSelector(),
                  if (!_isSearching) _buildSummaryCards(formatter),
                  if (!_isSearching && (_summary['income']! > 0 || _summary['expense']! > 0))
                    _buildChart(),
                  _buildTransactionList(formatter),
                ],
              ),
            ),
      floatingActionButton: _isSearching
          ? null
          : FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          AddTransactionScreen(headerId: widget.header.id!)),
                );
                if (result == true) _loadData();
              },
              label: const Text('Tambah'),
            ),
    );
  }

  Widget _buildMonthSelector() {
    final themeColor = Theme.of(context).primaryColor;
    return Container(
      color: themeColor,
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: () {
              setState(() => _selectedMonth =
                  DateTime(_selectedMonth.year, _selectedMonth.month - 1));
              _loadData();
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(_selectedMonth),
            style: const TextStyle(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: _selectedMonth.month == DateTime.now().month &&
                    _selectedMonth.year == DateTime.now().year
                ? null
                : () {
                    setState(() => _selectedMonth = DateTime(
                        _selectedMonth.year, _selectedMonth.month + 1));
                    _loadData();
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(NumberFormat formatter) {
    final initialBalance = _summary['initial_balance'] ?? 0;
    final themeColor = Theme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [themeColor, themeColor.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text('Saldo',
                    style: TextStyle(color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  formatter.format(_summary['balance']),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold),
                ),
                if (initialBalance > 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Saldo awal: ${formatter.format(initialBalance)}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                  child: _summaryCard('Pemasukan', _summary['income']!,
                      Colors.green, Icons.arrow_downward, formatter)),
              const SizedBox(width: 12),
              Expanded(
                  child: _summaryCard('Pengeluaran', _summary['expense']!,
                      Colors.red, Icons.arrow_upward, formatter)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, double amount, Color color, IconData icon,
      NumberFormat formatter) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                Text(formatter.format(amount),
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    final income = _summary['income']!;
    final expense = _summary['expense']!;
    final total = income + expense;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Distribusi',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: income,
                    color: Colors.green,
                    title: '${(income / total * 100).toStringAsFixed(0)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  PieChartSectionData(
                    value: expense,
                    color: Colors.red,
                    title: '${(expense / total * 100).toStringAsFixed(0)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
                sectionsSpace: 2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendItem(Colors.green, 'Pemasukan'),
              const SizedBox(width: 24),
              _legendItem(Colors.red, 'Pengeluaran'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      children: [
        Container(
            width: 12,
            height: 12,
            decoration:
                BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildTransactionList(NumberFormat formatter) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_isSearching ? 'Hasil Pencarian' : 'Transaksi Terbaru',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (_filteredTransactions.isEmpty)
            _buildEmptyState()
          else if (_isSearching)
            ...(_filteredTransactions.map((t) => TransactionCard(
                  transaction: t,
                  onDelete: () => _deleteTransaction(t.id!),
                  onTap: () => _editTransaction(t),
                )))
          else
            ...(_filteredTransactions.take(5).map((t) => TransactionCard(
                  transaction: t,
                  onDelete: () => _deleteTransaction(t.id!),
                  onTap: () => _editTransaction(t),
                ))),
          if (!_isSearching && _filteredTransactions.length > 5)
            TextButton(
              onPressed: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            HistoryScreen(headerId: widget.header.id!)));
                _loadData();
              },
              child: const Text('Lihat semua transaksi'),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_isSearching && _searchController.text.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
              const SizedBox(height: 12),
              Text('Tidak ada hasil',
                  style: TextStyle(fontSize: 16, color: Colors.grey[500])),
              const SizedBox(height: 4),
              Text('Coba kata kunci lain',
                  style: TextStyle(fontSize: 12, color: Colors.grey[400])),
            ],
          ),
        ),
      );
    }
    
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text('Belum ada transaksi bulan ini',
            style: TextStyle(color: Colors.grey)),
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
      _loadData();
    }
  }

  Future<void> _editTransaction(FinanceTransaction transaction) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AddTransactionScreen(
              headerId: widget.header.id!, transaction: transaction)),
    );
    if (result == true) _loadData();
  }
}
