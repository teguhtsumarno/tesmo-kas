import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../models/transaction_header.dart';
import '../models/category.dart' as cat;
import '../database/db_helper.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';
import 'history_screen.dart';

/// Filter periode transaksi
enum TransactionFilter { all, month }

/// Filter tipe transaksi
enum TransactionTypeFilter { all, income, expense }

// helper label
extension TransactionFilterLabel on TransactionFilter {
  String get label => this == TransactionFilter.all ? 'Semua' : 'Per Bulan';
}

extension TransactionTypeFilterLabel on TransactionTypeFilter {
  String get label {
    switch (this) {
      case TransactionTypeFilter.all:
        return 'Semua Tipe';
      case TransactionTypeFilter.income:
        return 'Pemasukan';
      case TransactionTypeFilter.expense:
        return 'Pengeluaran';
    }
  }
}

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
  TransactionTypeFilter _typeFilter = TransactionTypeFilter.all;
  String? _selectedCategory; // null = semua kategori
  DateTime _selectedMonth = DateTime.now();

  List<cat.Category> _allCategories = []; // master data kategori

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

  // ΓöÇΓöÇ Data Loading ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    // Load transaksi + kategori master secara parallel
    final results = await Future.wait([
      if (_activeFilter == TransactionFilter.all)
        DBHelper.instance.getTransactionsByHeader(widget.header.id!)
      else
        DBHelper.instance.getTransactionsByHeaderAndMonth(
          widget.header.id!,
          _selectedMonth.year,
          _selectedMonth.month,
        ),
      DBHelper.instance.getAllCategories(),
    ]);

    final transactions = results[0] as List<FinanceTransaction>;
    final categories = results[1] as List<cat.Category>;

    final Map<String, double> summary;
    if (_activeFilter == TransactionFilter.all) {
      summary = await DBHelper.instance.getSummaryByHeader(widget.header.id!);
    } else {
      summary = await DBHelper.instance.getSummaryByHeaderAndMonth(
        widget.header.id!,
        _selectedMonth.year,
        _selectedMonth.month,
      );
    }

    setState(() {
      _transactions = transactions;
      _allCategories = categories;
      _filteredTransactions = _applyFilters(transactions);
      _summary = summary;
      _isLoading = false;
    });
  }

  /// Terapkan semua filter (tipe + kategori) ke list transaksi
  List<FinanceTransaction> _applyFilters(List<FinanceTransaction> list) {
    var result = list;
    // Filter tipe
    switch (_typeFilter) {
      case TransactionTypeFilter.income:
        result = result.where((t) => t.type == TransactionType.income).toList();
        break;
      case TransactionTypeFilter.expense:
        result = result.where((t) => t.type == TransactionType.expense).toList();
        break;
      case TransactionTypeFilter.all:
        break;
    }
    // Filter kategori
    if (_selectedCategory != null) {
      result = result.where((t) => t.category == _selectedCategory).toList();
    }
    return result;
  }

  /// Daftar kategori dari master data, difilter sesuai tipe yang dipilih sementara
  List<cat.Category> _categoriesForType(TransactionTypeFilter typeFilter) {
    switch (typeFilter) {
      case TransactionTypeFilter.income:
        return _allCategories
            .where((c) => c.type == cat.CategoryType.income)
            .toList();
      case TransactionTypeFilter.expense:
        return _allCategories
            .where((c) => c.type == cat.CategoryType.expense)
            .toList();
      case TransactionTypeFilter.all:
        return _allCategories;
    }
  }

  // ΓöÇΓöÇ Search ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

  void _filterTransactions(String query) {
    setState(() {
      final base = _applyFilters(_transactions);
      if (query.isEmpty) {
        _filteredTransactions = base;
      } else {
        final q = query.toLowerCase();
        _filteredTransactions = base.where((t) {
          return t.title.toLowerCase().contains(q) ||
              t.category.toLowerCase().contains(q) ||
              (t.note ?? '').toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  // ΓöÇΓöÇ Build ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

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
          // Tombol filter ΓÇö badge merah jika ada filter aktif
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.filter_list),
                tooltip: 'Filter',
                onPressed: _showFilterSheet,
              ),
              if (_activeFilter != TransactionFilter.all ||
                  _typeFilter != TransactionTypeFilter.all ||
                  _selectedCategory != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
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
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  // Active filter strip ΓÇö tampil jika ada filter aktif
                  if (!_isSearching) _buildActiveFilterStrip(),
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

  // ΓöÇΓöÇ Filter Sheet ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

  void _showFilterSheet() {
    final themeColor = Theme.of(context).primaryColor;

    // Simpan state sementara di dalam sheet
    TransactionFilter tempPeriod = _activeFilter;
    TransactionTypeFilter tempType = _typeFilter;
    String? tempCategory = _selectedCategory;
    DateTime tempMonth = _selectedMonth;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
                top: 8,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Filter Transaksi',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800])),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempPeriod = TransactionFilter.all;
                            tempType = TransactionTypeFilter.all;
                            tempCategory = null;
                            tempMonth = DateTime.now();
                          });
                        },
                        child: Text('Reset',
                            style: TextStyle(color: themeColor)),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 8),

                  // ΓöÇΓöÇ Periode ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ
                  Text('Periode',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500])),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _sheetOptionChip(
                        label: 'Semua',
                        icon: Icons.list_alt_rounded,
                        selected: tempPeriod == TransactionFilter.all,
                        color: themeColor,
                        onTap: () => setSheetState(
                            () => tempPeriod = TransactionFilter.all),
                      ),
                      const SizedBox(width: 10),
                      _sheetOptionChip(
                        label: 'Per Bulan',
                        icon: Icons.calendar_month_rounded,
                        selected: tempPeriod == TransactionFilter.month,
                        color: themeColor,
                        onTap: () => setSheetState(
                            () => tempPeriod = TransactionFilter.month),
                      ),
                    ],
                  ),

                  // Month picker ΓÇö muncul jika pilih Per Bulan
                  if (tempPeriod == TransactionFilter.month) ...[
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: themeColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(Icons.chevron_left, color: themeColor),
                            onPressed: () => setSheetState(() {
                              tempMonth = DateTime(
                                  tempMonth.year, tempMonth.month - 1);
                            }),
                          ),
                          Text(
                            DateFormat('MMMM yyyy').format(tempMonth),
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: themeColor),
                          ),
                          IconButton(
                            icon: Icon(Icons.chevron_right,
                                color: tempMonth.month ==
                                            DateTime.now().month &&
                                        tempMonth.year == DateTime.now().year
                                    ? Colors.grey[300]
                                    : themeColor),
                            onPressed: tempMonth.month ==
                                        DateTime.now().month &&
                                    tempMonth.year == DateTime.now().year
                                ? null
                                : () => setSheetState(() {
                                      tempMonth = DateTime(tempMonth.year,
                                          tempMonth.month + 1);
                                    }),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // ΓöÇΓöÇ Tipe Transaksi ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ
                  Text('Tipe Transaksi',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500])),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _sheetOptionChip(
                        label: 'Semua',
                        icon: Icons.swap_vert_rounded,
                        selected: tempType == TransactionTypeFilter.all,
                        color: themeColor,
                        onTap: () => setSheetState(() {
                          tempType = TransactionTypeFilter.all;
                          tempCategory = null; // reset kategori saat tipe berubah
                        }),
                      ),
                      const SizedBox(width: 10),
                      _sheetOptionChip(
                        label: 'Pemasukan',
                        icon: Icons.arrow_downward_rounded,
                        selected: tempType == TransactionTypeFilter.income,
                        color: Colors.green,
                        onTap: () => setSheetState(() {
                          tempType = TransactionTypeFilter.income;
                          tempCategory = null;
                        }),
                      ),
                      const SizedBox(width: 10),
                      _sheetOptionChip(
                        label: 'Pengeluaran',
                        icon: Icons.arrow_upward_rounded,
                        selected: tempType == TransactionTypeFilter.expense,
                        color: Colors.red,
                        onTap: () => setSheetState(() {
                          tempType = TransactionTypeFilter.expense;
                          tempCategory = null;
                        }),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ΓöÇΓöÇ Kategori ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ
                  Text('Kategori',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[500])),
                  const SizedBox(height: 10),
                  Builder(builder: (_) {
                    final cats = _categoriesForType(tempType);
                    if (cats.isEmpty) {
                      return Text('Belum ada kategori',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[400]));
                    }
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Chip "Semua"
                        _sheetOptionChip(
                          label: 'Semua',
                          icon: Icons.grid_view_rounded,
                          selected: tempCategory == null,
                          color: themeColor,
                          onTap: () =>
                              setSheetState(() => tempCategory = null),
                        ),
                        // Chip per kategori dari master data
                        ...cats.map((c) {
                          final isIncome =
                              c.type == cat.CategoryType.income;
                          final chipColor =
                              isIncome ? Colors.green : Colors.red;
                          return _sheetOptionChip(
                            label: c.name,
                            icon: isIncome
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                            selected: tempCategory == c.name,
                            color: chipColor,
                            onTap: () =>
                                setSheetState(() => tempCategory = c.name),
                          );
                        }),
                      ],
                    );
                  }),

                  const SizedBox(height: 24),

                  // ΓöÇΓöÇ Tombol Terapkan ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        final periodChanged = tempPeriod != _activeFilter ||
                            tempMonth != _selectedMonth;
                        setState(() {
                          _activeFilter = tempPeriod;
                          _typeFilter = tempType;
                          _selectedCategory = tempCategory;
                          _selectedMonth = tempMonth;
                        });
                        if (periodChanged) {
                          _loadData();
                        } else {
                          setState(() {
                            _filteredTransactions = _applyFilters(_transactions);
                          });
                        }
                      },
                      child: const Text('Terapkan Filter'),
                    ),
                  ),
                ],
              ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetOptionChip({
    required String label,
    required IconData icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.12) : Colors.grey[100],
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? color : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: selected ? color : Colors.grey[500]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? color : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ΓöÇΓöÇ Active Filter Strip ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

  /// Strip tipis di bawah AppBar yang menampilkan filter aktif
  Widget _buildActiveFilterStrip() {
    final themeColor = Theme.of(context).primaryColor;
    final bool hasFilter = _activeFilter != TransactionFilter.all ||
        _typeFilter != TransactionTypeFilter.all ||
        _selectedCategory != null;

    if (!hasFilter) return const SizedBox.shrink();

    final List<String> activeLabels = [];
    if (_activeFilter == TransactionFilter.month) {
      activeLabels.add(DateFormat('MMM yyyy').format(_selectedMonth));
    }
    if (_typeFilter != TransactionTypeFilter.all) {
      activeLabels.add(_typeFilter.label);
    }
    if (_selectedCategory != null) {
      activeLabels.add(_selectedCategory!);
    }

    return Container(
      color: themeColor.withValues(alpha: 0.08),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.filter_list, size: 14, color: themeColor),
          const SizedBox(width: 6),
          Text('Filter aktif: ',
              style: TextStyle(
                  fontSize: 12,
                  color: themeColor,
                  fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(
              activeLabels.join(' ┬╖ '),
              style: TextStyle(
                  fontSize: 12,
                  color: themeColor,
                  fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          GestureDetector(
            onTap: () {
              setState(() {
                _activeFilter = TransactionFilter.all;
                _typeFilter = TransactionTypeFilter.all;
                _selectedCategory = null;
                _selectedMonth = DateTime.now();
              });
              _loadData();
            },
            child: Icon(Icons.close, size: 16, color: themeColor),
          ),
        ],
      ),
    );
  }

  // ΓöÇΓöÇ Month Display ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

  /// Strip info bulan yang dipilih (read-only, navigasi via filter sheet)
  Widget _buildMonthSelector() {
    final themeColor = Theme.of(context).primaryColor;
    return Container(
      color: themeColor,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.calendar_today, color: Colors.white70, size: 15),
          const SizedBox(width: 8),
          Text(
            DateFormat('MMMM yyyy').format(_selectedMonth),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ΓöÇΓöÇ Summary Cards ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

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
          // Saldo card ΓÇö selalu total semua transaksi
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
          // Pemasukan & Pengeluaran ΓÇö sesuai filter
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

  // ΓöÇΓöÇ Chart ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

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

  // ΓöÇΓöÇ Transaction List ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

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

    final String typeLabel = _typeFilter == TransactionTypeFilter.income
        ? 'pemasukan'
        : _typeFilter == TransactionTypeFilter.expense
            ? 'pengeluaran'
            : 'transaksi';

    final String catLabel =
        _selectedCategory != null ? ' kategori "$_selectedCategory"' : '';

    final msg = _activeFilter == TransactionFilter.month
        ? 'Belum ada $typeLabel$catLabel di ${DateFormat('MMMM yyyy').format(_selectedMonth)}'
        : 'Belum ada $typeLabel$catLabel';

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

  // ΓöÇΓöÇ Actions ΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇΓöÇ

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
