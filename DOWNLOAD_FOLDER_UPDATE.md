# Update Lokasi Penyimpanan File Export

## Perubahan

File hasil export Excel sekarang disimpan di **folder Download** HP, bukan lagi di folder Documents internal aplikasi.

## Lokasi File

### Android
- **Lokasi Baru**: `/storage/emulated/0/Download/` atau `/storage/emulated/0/Downloads/`
- **Cara Akses**: Buka aplikasi **File Manager** → **Download**

### iOS
- **Lokasi**: App Documents folder (tidak berubah)
- **Cara Akses**: Aplikasi **Files** → **On My iPhone** → **Tesmo Kas**

## Keuntungan

### Mudah Diakses
- ✅ File langsung terlihat di folder Download
- ✅ Tidak perlu mencari di folder internal aplikasi
- ✅ Bisa dibuka langsung dari File Manager
- ✅ Mudah dibagikan ke aplikasi lain

### Kompatibilitas
- ✅ Semua aplikasi spreadsheet bisa membuka
- ✅ Bisa dibuka dengan Excel, Google Sheets, dll
- ✅ Bisa dikirim via WhatsApp, Email, dll
- ✅ Bisa di-backup ke cloud storage

## Cara Menggunakan

### 1. Export File
1. Buka aplikasi Tesmo Kas
2. Tap icon download (hijau) pada buku kas
3. Tunggu pesan "Membuat file Excel..."
4. Notifikasi muncul: "Export Berhasil"
5. Pesan muncul: "File disimpan di folder Download"

### 2. Buka File
**Dari Notifikasi**:
- Tap notifikasi untuk membuka file langsung

**Dari File Manager**:
1. Buka aplikasi **File Manager** atau **Files**
2. Pilih **Download** atau **Downloads**
3. Cari file dengan nama: `[Nama Buku]_[Tanggal]_[Waktu].xlsx`
4. Tap file untuk membuka

### 3. Bagikan File
1. Buka File Manager → Download
2. Tap dan tahan file yang ingin dibagikan
3. Pilih **Share** atau **Bagikan**
4. Pilih aplikasi (WhatsApp, Email, Drive, dll)

## Format Nama File

```
[Nama Buku Kas]_[YYYYMMDD]_[HHmmss].xlsx
```

**Contoh**:
- `Kas Umum_20260425_143022.xlsx`
- `Kas Operasional_20260425_150530.xlsx`

## Lokasi Lengkap

### Android
```
/storage/emulated/0/Download/Kas_Umum_20260425_143022.xlsx
```
atau
```
/storage/emulated/0/Downloads/Kas_Umum_20260425_143022.xlsx
```

### Fallback
Jika folder Download tidak ditemukan, file akan disimpan di:
```
/data/data/com.example.finance_app/files/
```

## Troubleshooting

### File Tidak Ditemukan di Download

**Solusi 1**: Cek folder Downloads (dengan 's')
- Beberapa HP menggunakan nama "Downloads" bukan "Download"

**Solusi 2**: Gunakan aplikasi File Manager
- Buka File Manager
- Cari file dengan nama buku kas
- File akan muncul di hasil pencarian

**Solusi 3**: Cek notifikasi
- Tap notifikasi "Export Berhasil"
- File akan terbuka otomatis

### File Tidak Bisa Dibuka

**Solusi 1**: Install aplikasi spreadsheet
- Microsoft Excel
- Google Sheets
- WPS Office
- LibreOffice

**Solusi 2**: Cek format file
- Pastikan file berekstensi `.xlsx`
- Jangan ubah nama file

**Solusi 3**: Coba aplikasi lain
- Jika Excel tidak bisa, coba Google Sheets
- Atau sebaliknya

### Permission Denied

**Solusi**:
1. Buka **Settings** → **Apps** → **Tesmo Kas**
2. Pilih **Permissions**
3. Aktifkan **Storage** atau **Files and media**
4. Restart aplikasi

## Permissions

### Android Permissions
```xml
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
```

### Runtime Permissions
- Aplikasi akan meminta izin akses storage saat pertama kali export
- Tap **Allow** atau **Izinkan** untuk melanjutkan

## Tips

💡 **Tips Berguna**:
- Export secara berkala untuk backup data
- Simpan file ke cloud storage (Google Drive, OneDrive)
- Beri nama buku kas yang jelas agar mudah dicari
- Hapus file lama yang tidak diperlukan
- Bagikan file via email untuk arsip

## Aplikasi yang Direkomendasikan

### Untuk Membuka File
- **Microsoft Excel** (Gratis di Play Store)
- **Google Sheets** (Gratis di Play Store)
- **WPS Office** (Gratis di Play Store)

### Untuk Backup
- **Google Drive** (Gratis 15GB)
- **OneDrive** (Gratis 5GB)
- **Dropbox** (Gratis 2GB)

## Perubahan Teknis

### File Modified
- `lib/utils/excel_exporter.dart` - Ubah lokasi penyimpanan ke Download folder

### Kode Perubahan
```dart
// Sebelum
final directory = await getApplicationDocumentsDirectory();

// Sesudah
Directory? directory;
if (Platform.isAndroid) {
  directory = Directory('/storage/emulated/0/Download');
  if (!await directory.exists()) {
    directory = Directory('/storage/emulated/0/Downloads');
  }
}
```

## Version Information

- **Update Version**: 1.0.1
- **Date**: April 25, 2026
- **Status**: Production Ready

## Kesimpulan

File export sekarang disimpan di folder Download yang mudah diakses. Pengguna dapat langsung membuka file dari File Manager tanpa perlu mencari di folder internal aplikasi.

---

**Status**: ✅ Complete
**Lokasi**: Download Folder
**Akses**: Mudah dan Cepat
