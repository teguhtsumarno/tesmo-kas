import 'dart:io';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models/transaction.dart';
import '../models/transaction_header.dart';
import '../database/db_helper.dart';
import 'notification_service.dart';

class ExcelExporter {
  static Future<String> exportHeaderToExcel(TransactionHeader header) async {
    try {
      // Get all transactions for this header
      final transactions = await DBHelper.instance.getTransactionsByHeader(header.id!);
      
      // Get summary
      final summary = await DBHelper.instance.getHeaderSummary(header.id!);
      
      // Create Excel workbook
      final excel = Excel.createExcel();
      final sheet = excel['Sheet1'];
      
      // Add header information
      _addHeaderInfo(sheet, header, summary);
      
      // Add transactions
      _addTransactions(sheet, transactions);
      
      // Add summary
      _addSummary(sheet, transactions, header, summary);
      
      // Save file to Download folder
      final fileName = '${header.name}_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx';
      
      // Get Download directory
      Directory? directory;
      if (Platform.isAndroid) {
        // For Android, use external storage Download folder
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          // Fallback to Downloads folder
          directory = Directory('/storage/emulated/0/Downloads');
          if (!await directory.exists()) {
            // Fallback to app documents directory
            directory = await getApplicationDocumentsDirectory();
          }
        }
      } else {
        // For iOS, use app documents directory
        directory = await getApplicationDocumentsDirectory();
      }
      
      final filePath = '${directory.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(excel.encode()!);
      
      // Show notification
      await NotificationService().showExportNotification(fileName, filePath);
      
      return filePath;
    } catch (e) {
      throw Exception('Gagal membuat file Excel: $e');
    }
  }

  static void _addHeaderInfo(Sheet sheet, TransactionHeader header, Map<String, double> summary) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 2);
    
    // Title
    var cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0));
    cell.value = header.name;
    
    // Description
    if (header.description != null && header.description!.isNotEmpty) {
      var descCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1));
      descCell.value = header.description!;
    }
    
    // Export date
    var dateCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 2));
    dateCell.value = 'Tanggal Export: ${DateFormat('dd MMM yyyy HH:mm').format(DateTime.now())}';
    
    // Initial balance
    var initialCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 3));
    initialCell.value = 'Saldo Awal: ${formatter.format(header.initialBalance)}';
    
    // Empty row
    var emptyRow = 4;
    
    // Column headers
    final headers = ['Tanggal', 'Kategori', 'Keterangan', 'Tipe', 'Jumlah', 'Saldo'];
    for (int i = 0; i < headers.length; i++) {
      var cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: emptyRow));
      cell.value = headers[i];
    }
  }

  static void _addTransactions(Sheet sheet, List<FinanceTransaction> transactions) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 2);
    final dateFormatter = DateFormat('dd MMM yyyy');
    
    int rowIndex = 5;
    double runningBalance = 0;
    
    for (final transaction in transactions) {
      // Get category name
      final categoryName = transaction.category;
      
      // Calculate running balance
      if (transaction.type == TransactionType.income) {
        runningBalance += transaction.amount;
      } else {
        runningBalance -= transaction.amount;
      }
      
      // Date
      var dateCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
      dateCell.value = dateFormatter.format(transaction.date);
      
      // Category
      var categoryCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex));
      categoryCell.value = categoryName;
      
      // Description
      var descCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: rowIndex));
      descCell.value = transaction.note ?? '';
      
      // Type
      var typeCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: rowIndex));
      typeCell.value = transaction.type == TransactionType.income ? 'Pemasukan' : 'Pengeluaran';
      
      // Amount
      var amountCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: rowIndex));
      amountCell.value = formatter.format(transaction.amount);
      
      // Running balance
      var balanceCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: rowIndex));
      balanceCell.value = formatter.format(runningBalance);
      
      rowIndex++;
    }
  }

  static void _addSummary(Sheet sheet, List<FinanceTransaction> transactions, TransactionHeader header, Map<String, double> summary) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 2);
    
    int rowIndex = 5 + transactions.length + 2;
    
    // Summary title
    var titleCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
    titleCell.value = 'RINGKASAN';
    
    rowIndex++;
    
    // Initial balance
    var initialCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
    initialCell.value = 'Saldo Awal';
    var initialValueCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex));
    initialValueCell.value = formatter.format(header.initialBalance);
    
    rowIndex++;
    
    // Total income
    var incomeCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
    incomeCell.value = 'Total Pemasukan';
    var incomeValueCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex));
    incomeValueCell.value = formatter.format(summary['income'] ?? 0);
    
    rowIndex++;
    
    // Total expense
    var expenseCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
    expenseCell.value = 'Total Pengeluaran';
    var expenseValueCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex));
    expenseValueCell.value = formatter.format(summary['expense'] ?? 0);
    
    rowIndex++;
    
    // Final balance
    var balanceCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIndex));
    balanceCell.value = 'Saldo Akhir';
    var balanceValueCell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: rowIndex));
    balanceValueCell.value = formatter.format(summary['balance'] ?? 0);
  }
}
