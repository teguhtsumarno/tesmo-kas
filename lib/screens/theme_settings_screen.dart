import 'package:flutter/material.dart';
import '../models/theme_preference.dart';
import '../database/db_helper.dart';

class ThemeSettingsScreen extends StatefulWidget {
  final Function(AppTheme) onThemeChanged;

  const ThemeSettingsScreen({super.key, required this.onThemeChanged});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  late AppTheme _selectedTheme;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final pref = await DBHelper.instance.getThemePreference();
    setState(() {
      _selectedTheme = AppTheme.fromString(pref.themeName);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tema Aplikasi'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                Text(
                  'Pilih Warna Tema',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: AppTheme.values.length,
                  itemBuilder: (context, index) {
                    final theme = AppTheme.values[index];
                    final isSelected = _selectedTheme == theme;
                    return _buildThemeCard(theme, isSelected);
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildThemeCard(AppTheme theme, bool isSelected) {
    return GestureDetector(
      onTap: () async {
        setState(() => _selectedTheme = theme);
        await DBHelper.instance.updateThemePreference(theme.name);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tema diubah ke ${theme.label}'),
              duration: const Duration(milliseconds: 800),
              backgroundColor: theme.color,
            ),
          );
          // Pop dengan theme result agar main.dart rebuild
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) {
              Navigator.pop(context, theme);
            }
          });
        }
      },
      child: Card(
        elevation: isSelected ? 8 : 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: isSelected
              ? BorderSide(color: theme.color, width: 3)
              : BorderSide.none,
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // Preview AppBar
              Container(
                height: 40,
                decoration: BoxDecoration(
                  color: theme.color,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    topRight: Radius.circular(14),
                  ),
                ),
                child: const Row(
                  children: [
                    SizedBox(width: 8),
                    Icon(Icons.menu, color: Colors.white, size: 18),
                    Spacer(),
                    Icon(Icons.settings, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                  ],
                ),
              ),
              // Preview Content
              Expanded(
                child: Container(
                  color: Colors.grey[50],
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Preview Button
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: theme.color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Button',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Theme name
                      Text(
                        theme.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Selected indicator
                      if (isSelected)
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: theme.color,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
