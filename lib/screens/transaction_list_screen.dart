import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../models/transaction_header.dart';
import '../database/db_helper.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';
import 'history_screen.dart';

/// Mode filter tampilan transaksi
enum TransactionFilter { all, month }

class TransactionListScreen extends StatefulWidget {
  final TransactionHeader header;

  const TransactionListScreen({super.key, required this.header});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  List<FinanceTransaction> _transactions = [];
  List<FinanceTransaction> _filteredTransactions = [];
  Map<String, double> _summary = {
    'income': 0,
    'expense': 0,
    'balance': 0,
    'initial_balance': 0,
  };

  TransactionFilter _activeFilter = TransactionFilter.all;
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

  // ── Data Loading ─────────────────────────────────────────────

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    List<FinanceTransaction> transactions;
    Map<String, double> summary;

    if (_activeFilter == TransactionFilter.all) {
      // Semua transaksi, saldo = total semua
      transactions = await DBHelper.instance.getTransactionsByHeader(widget.header.id!);
      summary = await DBHelper.instance.getSummaryByHeader(widget.header.id!);
    } else {
      // Filter per bulan — saldo tetap total semua, income/expense per bulan
      transactions = await DBHelper.instance.getTransactionsByHeaderAndMonth(
        widget.header.id!,
        _selectedMonth.year,
        _selectedMonth.month,
      );
      summary = await DBHelper.instance.getSummaryByHeaderAndMonth(
        widget.header.id!,
        _selectedMonth.year,
        _selectedMonth.month,
      );
    }

    setState(() {
      _transactions = transactions;
      _filteredTransactions = transactions;
      _summary = summary;
      _isLoading = false;
    });
  }

  // ── Search ───────────────────────────────────────────────────

  void _filterTransactions(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredTransactions = _transactions;
      } else {
        final q = query.toLowerCase();
        _filteredTransactions = _transactions.where((t) {
          return t.title.toLowerCase().contains(q) ||
              t.category.toLowerCase().contains(q) ||
              (t.note ?? '').toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  // ── Build ────────────────────────────────────────────────────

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
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 17)),
                  if (widget.header.description != null &&
                      widget.header.description!.isNotEmpty)
                    Text(widget.header.description!,
                        style: const TextStyle(
                            fontSize: 11, color: Colors.white70)),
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
                        HistoryScreen(headerId: widget.header.id!)),
              );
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
                  // Filter bar selalu tampil (kecuali saat search)
                  if (!_isSearching) _buildFilterBar(),
                  // Month selector hanya tampil saat filter = bulan
                  if (!_isSearching &&
                      _activeFilter == TransactionFilter.month)
                    _buildMonthSelector(),
                  if (!_isSearching) _buildSummaryCards(formatter),
                  if (!_isSearching &&
                      (_summary['income']! > 0 || _summary['expense']! > 0))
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
                      builder: (_) => AddTransactionScreen(
                          headerId: widget.header.id!)),
                );
                if (result == true) _loadData();
              },
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
    );
  }

  // ── Filter Bar ───────────────────────────────────────────────

  Widget _buildFilterBar() {
    final themeColor = Theme.of(context).primaryColor;
    return Container(
      color: themeColor,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          _filterChip(
            label: 'Semua',
            icon: Icons.list_alt,
            selected: _activeFilter == TransactionFilter.all,
            onTap: () {
              if (_activeFilter != TransactionFilter.all) {
                setState(() => _activeFilter = TransactionFilter.all);
                _loadData();
              }
            },
          ),
          const SizedBox(width: 8),
          _filterChip(
            label: 'Per Bulan',
            icon: Icons.calendar_month,
            selected: _activeFilter == TransactionFilter.month,
            onTap: () {
              if (_activeFilter != TransactionFilter.month) {
                setState(() => _activeFilter = TransactionFilter.month);
                _loadData();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.white : Colors.white54,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 15,
                color: selected
                    ? Theme.of(context).primaryColor
                    : Colors.white),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? Theme.of(context).primaryColor
                    : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Month Selector ───────────────────────────────────────────

  Widget _buildMonthSelector() {
    final themeColor = Theme.of(context).primaryColor;
    return Container(
      color: themeColor.withValues(alpha: 0.85),
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: () {
              setState(() => _selectedMonth = DateTime(
                  _selectedMonth.year, _selectedMonth.month - 1));
              _loadData();
            },
          ),
          Text(
            DateFormat('MMMM yyyy').format(_selectedMonth),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold),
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

  // ── Summary Cards ────────────────────────────────────────────

  Widget _buildSummaryCards(NumberFormat formatter) {
    final initialBalance = _summary['initial_balance'] ?? 0;
    final themeColor = Theme.of(context).primaryColor;

    // Label pemasukan/pengeluaran sesuai filter
    final periodLabel = _activeFilter == TransactionFilter.month
        ? DateFormat('MMM yyyy').format(_selectedMonth)
        : 'Semua';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Saldo card — selalu total semua transaksi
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
                    style:
                        const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
                const SizedBox(height: 4),
                const Text(
                  'Total semua transaksi',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Pemasukan & Pengeluaran — sesuai filter
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  'Pemasukan',
                  _summary['income']!,
                  Colors.green,
                  Icons.arrow_downward,
                  formatter,
                  subtitle: periodLabel,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Pengeluaran',
                  _summary['expense']!,
                  Colors.red,
                  Icons.arrow_upward,
                  formatter,
                  subtitle: periodLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(
    String label,
    double amount,
    Color color,
    IconData icon,
    NumberFormat formatter, {
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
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
                    style:
                        TextStyle(color: Colors.grey[600], fontSize: 12)),
                Text(
                  formatter.format(amount),
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
                if (subtitle != null)
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.grey[400], fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Chart ────────────────────────────────────────────────────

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
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _activeFilter == TransactionFilter.month
                ? 'Distribusi ${DateFormat('MMMM yyyy').format(_selectedMonth)}'
                : 'Distribusi Semua Transaksi',
            style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: income,
                    color: Colors.green,
                    title:
                        '${(income / total * 100).toStringAsFixed(0)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                  PieChartSectionData(
                    value: expense,
                    color: Colors.red,
                    title:
                        '${(expense / total * 100).toStringAsFixed(0)}%',
                    radius: 60,
                    titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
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
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  // ── Transaction List ─────────────────────────────────────────

  Widget _buildTransactionList(NumberFormat formatter) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isSearching ? 'Hasil Pencarian' : 'Transaksi',
            style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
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
                          HistoryScreen(headerId: widget.header.id!)),
                );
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

    final msg = _activeFilter == TransactionFilter.month
        ? 'Belum ada transaksi di ${DateFormat('MMMM yyyy').format(_selectedMonth)}'
        : 'Belum ada transaksi';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 60, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(msg,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[500])),
          ],
        ),
      ),
    );
  }

  // ── Actions ──────────────────────────────────────────────────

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
