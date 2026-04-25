import 'package:flutter/material.dart';

enum AppTheme {
  blue('Blue', Color(0xFF1976D2)),
  lightBlue('Light Blue', Color(0xFF42A5F5)),
  green('Green', Color(0xFF388E3C)),
  lightGreen('Light Green', Color(0xFF66BB6A)),
  red('Red', Color(0xFFD32F2F)),
  lightRed('Light Red', Color(0xFFEF5350)),
  purple('Purple', Color(0xFF7B1FA2)),
  lightPurple('Light Purple', Color(0xFFAB47BC)),
  orange('Orange', Color(0xFFF57C00)),
  lightOrange('Light Orange', Color(0xFFFFB74D)),
  teal('Teal', Color(0xFF00897B)),
  lightTeal('Light Teal', Color(0xFF26A69A)),
  indigo('Indigo', Color(0xFF3F51B5)),
  lightIndigo('Light Indigo', Color(0xFF5C6BC0)),
  pink('Pink', Color(0xFFC2185B)),
  lightPink('Light Pink', Color(0xFFEC407A));

  final String label;
  final Color color;

  const AppTheme(this.label, this.color);

  static AppTheme fromString(String value) {
    return AppTheme.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AppTheme.blue,
    );
  }
}

class ThemePreference {
  final int? id;
  final String themeName;

  ThemePreference({
    this.id,
    required this.themeName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'theme_name': themeName,
    };
  }

  factory ThemePreference.fromMap(Map<String, dynamic> map) {
    return ThemePreference(
      id: map['id'],
      themeName: map['theme_name'] ?? 'blue',
    );
  }
}
