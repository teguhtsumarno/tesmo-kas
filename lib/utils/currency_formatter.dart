import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Formatter untuk input currency dengan thousand separator
class CurrencyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Jika input kosong
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Hapus semua karakter non-digit
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    // Jika tidak ada digit
    if (digitsOnly.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Format dengan thousand separator
    final formatted = _formatWithSeparator(digitsOnly);

    // Update cursor position
    return newValue.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  /// Format angka dengan thousand separator (titik)
  String _formatWithSeparator(String digits) {
    // Balik string untuk memproses dari belakang
    final reversed = digits.split('').reversed.join();

    // Tambahkan titik setiap 3 digit
    final buffer = StringBuffer();
    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(reversed[i]);
    }

    // Balik kembali
    return buffer.toString().split('').reversed.join();
  }

  /// Parse formatted string ke double
  static double parseFormattedValue(String value) {
    // Hapus semua titik (thousand separator)
    final cleaned = value.replaceAll('.', '').replaceAll(',', '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  /// Format double ke display string dengan Rp
  static String formatDisplay(double value) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 2,
    );
    return formatter.format(value);
  }

  /// Format double ke input string (tanpa Rp, hanya dengan titik)
  static String formatForInput(double value) {
    final intValue = value.toInt();
    final digits = intValue.toString();

    // Format dengan thousand separator
    final reversed = digits.split('').reversed.join();
    final buffer = StringBuffer();
    for (int i = 0; i < reversed.length; i++) {
      if (i > 0 && i % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(reversed[i]);
    }
    return buffer.toString().split('').reversed.join();
  }
}
