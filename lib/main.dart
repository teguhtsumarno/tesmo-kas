import 'package:flutter/material.dart';
import 'models/theme_preference.dart';
import 'database/db_helper.dart';
import 'utils/notification_service.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initialize();
  await NotificationService().requestPermissions();
  runApp(const FinanceApp());
}

class FinanceApp extends StatefulWidget {
  const FinanceApp({super.key});

  @override
  State<FinanceApp> createState() => _FinanceAppState();
}

class _FinanceAppState extends State<FinanceApp> {
  AppTheme _currentTheme = AppTheme.blue;
  bool _isLoadingTheme = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final pref = await DBHelper.instance.getThemePreference();
    setState(() {
      _currentTheme = AppTheme.fromString(pref.themeName);
      _isLoadingTheme = false;
    });
  }

  void _onThemeChanged(AppTheme theme) {
    setState(() => _currentTheme = theme);
  }

  ThemeData _buildTheme(AppTheme theme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: theme.color,
        brightness: Brightness.light,
      ),
      // AppBar theme
      appBarTheme: AppBarTheme(
        backgroundColor: theme.color,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: false,
      ),
      // Button theme - ElevatedButton
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
      ),
      // TextButton theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: theme.color,
        ),
      ),
      // OutlinedButton theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: theme.color,
          side: BorderSide(color: theme.color),
        ),
      ),
      // FAB theme
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: theme.color,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      // Segmented button theme
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return theme.color;
            }
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return Colors.white;
            }
            return Colors.grey[600];
          }),
          side: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return BorderSide(color: theme.color, width: 2);
            }
            return BorderSide(color: Colors.grey[300]!, width: 1);
          }),
        ),
      ),
      // Tab bar theme
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
      ),
      // Scaffold background
      scaffoldBackgroundColor: Colors.grey[50],
      // Card theme
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: theme.color, width: 2),
        ),
        prefixIconColor: theme.color,
        labelStyle: TextStyle(color: theme.color),
      ),
      // ListTile theme
      listTileTheme: ListTileThemeData(
        selectedColor: theme.color,
        selectedTileColor: theme.color.withValues(alpha: 0.1),
      ),
      // Icon theme
      iconTheme: IconThemeData(color: theme.color),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingTheme) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: Colors.blue[700],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Tesmo Kas',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(_currentTheme),
      home: SplashScreen(onThemeChanged: _onThemeChanged),
    );
  }
}
