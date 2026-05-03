import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/transaction_header.dart';
import '../models/theme_preference.dart';
import '../utils/excel_exporter.dart';
import 'transaction_list_screen.dart';
import 'add_header_screen.dart';
import 'settings_screen.dart';

class HeaderListScreen extends StatefulWidget {
  const HeaderListScreen({super.key});

  @override
  State<HeaderListScreen> createState() => _HeaderListScreenState();
}

class _HeaderListScreenState extends State<HeaderListScreen> {
  List<TransactionHeader> _headers = [];
  List<TransactionHeader> _filteredHeaders = [];
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadHeaders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHeaders() async {
    setState(() => _isLoading = true);
    final headers = await DBHelper.instance.getAllHeaders();
    setState(() {
      _headers = headers;
      _filteredHeaders = headers;
      _isLoading = false;
    });
  }

  void _filterHeaders(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredHeaders = _headers;
      } else {
        _filteredHeaders = _headers.where((header) {
          final nameLower = header.name.toLowerCase();
          final descLower = (header.description ?? '').toLowerCase();
          final queryLower = query.toLowerCase();
          return nameLower.contains(queryLower) || descLower.contains(queryLower);
        }).toList();
      }
    });
  }

  void _onThemeChanged(AppTheme theme) {
    // Trigger rebuild dengan theme baru
    if (mounted) {
      // Notify parent (main.dart) untuk rebuild dengan theme baru
      // Ini akan di-handle di main.dart dengan setState
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Cari buku kas...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: _filterHeaders,
              )
            : const Text('Tesmo Kas', style: TextStyle(fontWeight: FontWeight.bold)),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  _filterHeaders('');
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(onThemeChanged: _onThemeChanged),
                ),
              );
              // Jika ada result (theme dipilih), rebuild dengan theme baru
              if (result is AppTheme && mounted) {
                setState(() {
                  // Trigger rebuild - theme sudah berubah di main.dart
                });
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredHeaders.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadHeaders,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                    itemCount: _filteredHeaders.length,
                    itemBuilder: (context, index) =>
                        _buildHeaderCard(_filteredHeaders[index]),
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHeader,
        icon: const Icon(Icons.add),
        label: const Text('Buku Kas Baru'),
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
    
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.book_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Belum ada buku kas',
              style: TextStyle(fontSize: 18, color: Colors.grey[500])),
          const SizedBox(height: 8),
          Text('Tap tombol di bawah untuk membuat buku kas baru',
              style: TextStyle(fontSize: 13, color: Colors.grey[400])),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(TransactionHeader header) {
    return FutureBuilder<Map<String, double>>(
      future: DBHelper.instance.getHeaderSummary(header.id!),
      builder: (context, snapshot) {
        final summary = snapshot.data;
        final balance = summary?['balance'] ?? 0;
        final formatter =
            NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 2);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 2,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TransactionListScreen(header: header),
                ),
              );
              _loadHeaders();
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.account_balance_wallet,
                        color: Colors.blue, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(header.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        if (header.description != null &&
                            header.description!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(header.description!,
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd MMM yyyy').format(header.createdAt),
                          style:
                              TextStyle(color: Colors.grey[400], fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2))
                      else
                        Text(
                          formatter.format(balance),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: balance >= 0 ? Colors.green[700] : Colors.red,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _actionIcon(Icons.download_outlined, Colors.green, () => _exportHeader(header)),
                          const SizedBox(width: 4),
                          _actionIcon(Icons.edit_outlined, Colors.blue, () => _editHeader(header)),
                          const SizedBox(width: 4),
                          _actionIcon(Icons.delete_outline, Colors.red, () => _deleteHeader(header)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _actionIcon(IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }

  Future<void> _addHeader() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddHeaderScreen()),
    );
    if (result == true) _loadHeaders();
  }

  Future<void> _editHeader(TransactionHeader header) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddHeaderScreen(header: header)),
    );
    if (result == true) _loadHeaders();
  }

  Future<void> _deleteHeader(TransactionHeader header) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku Kas'),
        content: Text(
            'Hapus "${header.name}"? Semua transaksi di dalamnya akan ikut terhapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child:
                  const Text('Hapus', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await DBHelper.instance.deleteHeader(header.id!);
      _loadHeaders();
    }
  }

  Future<void> _exportHeader(TransactionHeader header) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Membuat file Excel...')),
      );
      
      await ExcelExporter.exportHeaderToExcel(header);
      
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('File disimpan di folder Download'),
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'OK',
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuat file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
