# 💰 Catatan Keuangan

Aplikasi pencatatan keuangan pribadi sederhana berbasis **Flutter**. Semua data
disimpan **secara lokal di perangkat** (SQLite) — tanpa internet, tanpa akun.

## ✨ Fitur

- **Pemasukan & Pengeluaran** — catat transaksi dengan kategori, tanggal, dan catatan.
- **Dashboard** — saldo terkini + ringkasan pemasukan/pengeluaran bulan berjalan.
- **Daftar Transaksi** — dikelompokkan per tanggal, dengan filter (Semua / Pemasukan / Pengeluaran).
- **Laporan Mingguan** — grafik arus kas harian (Senin–Minggu).
- **Laporan Bulanan** — grafik arus kas per minggu + rincian pengeluaran per kategori.
- **Edit & Hapus** transaksi kapan saja.
- Format **Rupiah** dan tanggal berbahasa Indonesia.

## 🧱 Teknologi

| Kebutuhan | Paket |
|-----------|-------|
| Database lokal | `sqflite` + `path` |
| Format mata uang & tanggal | `intl` |
| Grafik | `fl_chart` |
| Bahasa Indonesia | `flutter_localizations` |

## 📁 Struktur

```
lib/
├── main.dart                       # Entry point + tema + locale
├── models/                         # TransactionModel, Category, TransactionType
├── database/database_helper.dart   # SQLite CRUD + query laporan
├── repositories/                   # TransactionRepository (ChangeNotifier)
├── utils/                          # Formatters (Rp) & perhitungan tanggal
├── theme/app_theme.dart            # Palet warna & tema Material 3
├── widgets/                        # Widget bersama (TransactionTile)
└── screens/                        # Beranda, Transaksi, Laporan, Form, Detail
```

## 🚀 Menjalankan

```bash
flutter pub get
flutter run            # ke emulator / HP yang terhubung
```

Membuat APK untuk dipasang di HP Android:

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
```
