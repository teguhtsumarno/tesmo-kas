# Excel Export Feature

## Overview

The Excel export feature allows users to export each financial book (buku kas) to an Excel file (.xlsx format) with complete transaction data and summaries.

## Features

### Export Functionality
- **One-click Export**: Green download icon on each header card in the main list
- **Complete Data**: Exports all transactions for the selected header
- **Formatted Output**: Professional Excel format with headers, summaries, and running balance
- **Automatic Naming**: Files are named with header name and timestamp (e.g., `Kas Umum_20260425_143022.xlsx`)
- **Document Storage**: Files are saved to the app's documents directory

### Excel File Contents

#### Header Section
- Book name (title)
- Book description (if available)
- Export date and time
- Initial balance (saldo awal)

#### Transaction Table
Columns:
- **Tanggal** (Date): Transaction date in dd MMM yyyy format
- **Kategori** (Category): Transaction category
- **Keterangan** (Description): Transaction notes
- **Tipe** (Type): Income (Pemasukan) or Expense (Pengeluaran)
- **Jumlah** (Amount): Transaction amount in Rp format with 2 decimal places
- **Saldo** (Balance): Running balance after each transaction

#### Summary Section
- **Saldo Awal** (Initial Balance): Opening balance of the book
- **Total Pemasukan** (Total Income): Sum of all income transactions
- **Total Pengeluaran** (Total Expenses): Sum of all expense transactions
- **Saldo Akhir** (Final Balance): Closing balance

## Implementation Details

### Files Added
- `lib/utils/excel_exporter.dart` - Excel export utility class

### Files Modified
- `lib/screens/header_list_screen.dart` - Added export button and export method
- `pubspec.yaml` - Added `excel: ^2.1.0` dependency

### Dependencies
- **excel**: ^2.1.0 - Excel file generation library

## How to Use

1. Open the app and view the list of financial books (buku kas)
2. On each header card, you'll see three action icons:
   - 📥 **Green Download Icon** - Export to Excel
   - ✏️ **Blue Edit Icon** - Edit header
   - 🗑️ **Red Delete Icon** - Delete header
3. Tap the green download icon to export
4. A loading message will appear: "Membuat file Excel..."
5. Once complete, a success message shows: "File berhasil disimpan: [Header Name].xlsx"
6. The file is saved to the device's documents directory

## File Location

Exported Excel files are saved to:
- **Android**: `/storage/emulated/0/Documents/` (or app-specific documents directory)
- **iOS**: App Documents folder (accessible via Files app)

## Error Handling

If export fails, an error message will display:
- "Gagal membuat file: [error details]"

Common issues:
- Insufficient storage space
- Permission issues (ensure app has file write permissions)
- No transactions in the header

## Currency Formatting

All amounts in the Excel file are formatted as:
- **Format**: Rp X.XXX,XX (Indonesian Rupiah)
- **Decimal Places**: 2
- **Thousand Separator**: Dot (.)
- **Decimal Separator**: Comma (,)

## Example Export

```
Kas Umum
Kas Operasional Bulanan
Tanggal Export: 25 Apr 2026 14:30
Saldo Awal: Rp 1.000.000,00

Tanggal      | Kategori  | Keterangan        | Tipe       | Jumlah        | Saldo
25 Apr 2026  | Gaji      | Gaji Bulan April  | Pemasukan  | Rp 5.000.000,00 | Rp 6.000.000,00
26 Apr 2026  | Makanan   | Makan siang       | Pengeluaran| Rp 50.000,00  | Rp 5.950.000,00

RINGKASAN
Saldo Awal: Rp 1.000.000,00
Total Pemasukan: Rp 5.000.000,00
Total Pengeluaran: Rp 50.000,00
Saldo Akhir: Rp 5.950.000,00
```

## Technical Notes

- Uses the `excel` package for .xlsx file generation
- Transactions are sorted by date (newest first) in the database
- Running balance is calculated sequentially through all transactions
- File encoding is UTF-8 for proper Indonesian character support
- Files are encoded as binary Excel format (.xlsx)

## Future Enhancements

Possible improvements:
- Export to CSV format
- Email export directly from app
- Monthly/yearly filtered exports
- Custom date range exports
- Multiple header batch export
- PDF export option
