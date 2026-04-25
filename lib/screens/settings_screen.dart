import 'package:flutter/material.dart';
import '../models/theme_preference.dart';
import 'category_master_screen.dart';
import 'theme_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  final Function(AppTheme)? onThemeChanged;

  const SettingsScreen({super.key, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          _buildSection('Tampilan'),
          _buildMenuItem(
            context,
            icon: Icons.palette_outlined,
            title: 'Tema Aplikasi',
            subtitle: 'Ubah warna tema aplikasi',
            onTap: () async {
              final navigator = Navigator.of(context);
              final result = await navigator.push(
                MaterialPageRoute(
                  builder: (_) => ThemeSettingsScreen(
                    onThemeChanged: widget.onThemeChanged ?? (_) {},
                  ),
                ),
              );
              // Jika ada result (theme dipilih), pop settings juga
              if (result is AppTheme && mounted) {
                navigator.pop(result);
              }
            },
          ),
          const Divider(height: 1),
          
          const SizedBox(height: 16),
          _buildSection('Master Data'),
          _buildMenuItem(
            context,
            icon: Icons.category_outlined,
            title: 'Kategori Transaksi',
            subtitle: 'Kelola kategori pemasukan dan pengeluaran',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoryMasterScreen()),
            ),
          ),
          const Divider(height: 1),
          
          const SizedBox(height: 16),
          _buildSection('Tentang'),
          _buildMenuItem(
            context,
            icon: Icons.info_outline,
            title: 'Versi Aplikasi',
            subtitle: '1.0.0',
            onTap: null,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      trailing: onTap != null ? const Icon(Icons.chevron_right, color: Colors.grey) : null,
      onTap: onTap,
    );
  }
}
