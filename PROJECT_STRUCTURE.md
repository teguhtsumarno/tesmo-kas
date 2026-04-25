# Tesmo Kas - Project Structure

## Overview
Tesmo Kas adalah aplikasi pencatatan keuangan offline untuk Android dan iOS yang dibangun dengan Flutter.

## Fitur Utama
- ✅ Manajemen Buku Kas (Multiple Headers)
- ✅ Pencatatan Transaksi (Pemasukan & Pengeluaran)
- ✅ Kategori Kustom
- ✅ Laporan Bulanan dengan Grafik
- ✅ Export ke Excel
- ✅ Notifikasi Export
- ✅ Pencarian Transaksi & Buku Kas
- ✅ Tema Warna Dinamis (16 pilihan)
- ✅ Database SQLite Lokal
- ✅ Format Mata Uang Indonesia

## Struktur Folder

```
finance_app/
├── lib/
│   ├── database/
│   │   └── db_helper.dart              # SQLite database helper
│   ├── models/
│   │   ├── category.dart               # Model kategori
│   │   ├── theme_preference.dart       # Model preferensi tema
│   │   ├── transaction.dart            # Model transaksi
│   │   └── transaction_header.dart     # Model buku kas
│   ├── screens/
│   │   ├── add_header_screen.dart      # Form tambah/edit buku kas
│   │   ├── add_transaction_screen.dart # Form tambah/edit transaksi
│   │   ├── category_master_screen.dart # Manajemen kategori
│   │   ├── header_list_screen.dart     # Daftar buku kas (home)
│   │   ├── history_screen.dart         # Riwayat semua transaksi
│   │   ├── home_screen.dart            # Detail buku kas & transaksi
│   │   ├── settings_screen.dart        # Pengaturan aplikasi
│   │   ├── splash_screen.dart          # Splash screen dengan logo
│   │   └── theme_settings_screen.dart  # Pengaturan tema warna
│   ├── utils/
│   │   ├── currency_formatter.dart     # Format input mata uang
│   │   ├── excel_exporter.dart         # Export ke Excel
│   │   └── notification_service.dart   # Notifikasi Android
│   ├── widgets/
│   │   └── transaction_card.dart       # Widget kartu transaksi
│   └── main.dart                       # Entry point aplikasi
├── assets/
│   └── images/
│       └── logo.png                    # Logo aplikasi
├── android/                            # Konfigurasi Android
├── ios/                                # Konfigurasi iOS
├── pubspec.yaml                        # Dependencies
└── README.md                           # Dokumentasi

```

## Dependencies Utama
- `sqflite` - Database lokal
- `path_provider` - Akses file system
- `intl` - Format mata uang & tanggal
- `fl_chart` - Grafik pie chart
- `excel` - Export ke Excel
- `flutter_local_notifications` - Notifikasi
- `open_file` - Buka file hasil export

## Database Schema

### transaction_headers
- id (PRIMARY KEY)
- name (TEXT)
- description (TEXT)
- initial_balance (REAL)
- created_at (TEXT)

### transactions
- id (PRIMARY KEY)
- header_id (FOREIGN KEY)
- title (TEXT)
- amount (REAL)
- type (TEXT: income/expense)
- category (TEXT)
- note (TEXT)
- date (TEXT)

### categories
- id (PRIMARY KEY)
- name (TEXT)
- type (TEXT: income/expense)
- icon (TEXT)
- is_default (INTEGER)

### theme_preferences
- id (PRIMARY KEY)
- theme_name (TEXT)

## Build Commands

### Android APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### iOS (Requires macOS)
```bash
flutter build ios --release
```

## File Export
File Excel hasil export disimpan di: `/storage/emulated/0/Download/`
Format nama: `Tesmo_Kas_[Nama_Buku]_[Tanggal].xlsx`

## Tema Warna
16 pilihan warna tersedia:
- Blue, Indigo, Purple, Pink (darker)
- Red, Orange, Amber, Green (darker)
- Light Blue, Light Indigo, Light Purple, Light Pink
- Light Red, Light Orange, Light Amber, Light Green

## Versi
- App Version: 1.0.0+1
- Flutter SDK: >=3.0.0 <4.0.0
- Platform: Android & iOS only
