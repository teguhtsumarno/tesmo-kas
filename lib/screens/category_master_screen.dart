import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/category.dart';

class CategoryMasterScreen extends StatefulWidget {
  const CategoryMasterScreen({super.key});

  @override
  State<CategoryMasterScreen> createState() => _CategoryMasterScreenState();
}

class _CategoryMasterScreenState extends State<CategoryMasterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Category> _expenseCategories = [];
  List<Category> _incomeCategories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    final expense = await DBHelper.instance.getCategoriesByType(CategoryType.expense);
    final income = await DBHelper.instance.getCategoriesByType(CategoryType.income);
    setState(() {
      _expenseCategories = expense;
      _incomeCategories = income;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Kategori'),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCategoryList(_expenseCategories, CategoryType.expense),
                _buildCategoryList(_incomeCategories, CategoryType.income),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCategory(
          _tabController.index == 0 ? CategoryType.expense : CategoryType.income,
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildCategoryList(List<Category> categories, CategoryType type) {
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.category_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text('Belum ada kategori',
                style: TextStyle(color: Colors.grey[500], fontSize: 15)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: type == CategoryType.expense
                  ? Colors.red.withValues(alpha: 0.1)
                  : Colors.green.withValues(alpha: 0.1),
              child: Icon(
                Icons.label_outline,
                color: type == CategoryType.expense ? Colors.red : Colors.green,
                size: 20,
              ),
            ),
            title: Text(category.name,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: category.isDefault
                ? Text('Kategori bawaan',
                    style: TextStyle(fontSize: 11, color: Colors.grey[500]))
                : null,
            trailing: category.isDefault
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        color: Colors.blue,
                        onPressed: () => _editCategory(category),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20),
                        color: Colors.red,
                        onPressed: () => _deleteCategory(category),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Future<void> _addCategory(CategoryType type) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _CategoryDialog(
        title: 'Tambah Kategori ${type == CategoryType.expense ? 'Pengeluaran' : 'Pemasukan'}',
        initialName: '',
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      final category = Category(
        name: result.trim(),
        type: type,
        isDefault: false,
      );
      await DBHelper.instance.insertCategory(category);
      _loadCategories();
    }
  }

  Future<void> _editCategory(Category category) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _CategoryDialog(
        title: 'Edit Kategori',
        initialName: category.name,
      ),
    );

    if (result != null && result.trim().isNotEmpty) {
      final updated = Category(
        id: category.id,
        name: result.trim(),
        type: category.type,
        isDefault: category.isDefault,
      );
      await DBHelper.instance.updateCategory(updated);
      _loadCategories();
    }
  }

  Future<void> _deleteCategory(Category category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text('Hapus kategori "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.deleteCategory(category.id!);
      _loadCategories();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _CategoryDialog extends StatefulWidget {
  final String title;
  final String initialName;

  const _CategoryDialog({required this.title, required this.initialName});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Nama Kategori',
          border: OutlineInputBorder(),
        ),
        textCapitalization: TextCapitalization.words,
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Simpan'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
