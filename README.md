# NafasGaji

**NafasGaji** adalah aplikasi manajemen keuangan pribadi berbasis **Flutter (Android)** yang bekerja **100% offline-first** tanpa autentikasi/login. Dibangun dengan arsitektur **MVVM + Riverpod** dan database lokal **Drift (SQLite)** yang dirancang terstruktur agar siap dikembangkan ke sinkronisasi server (**MySQL / PostgreSQL**) di masa depan.

> Dokumen spesifikasi produk lengkap tersedia di [docs/PRD.md](docs/PRD.md).

---

## Daftar Isi
- [Fitur Utama](#fitur-utama)
- [Arsitektur & Tech Stack](#arsitektur--tech-stack)
- [Struktur Proyek](#struktur-proyek)
- [Skema Database Lokal (Drift)](#skema-database-lokal-drift)
- [Build Variants Android (Dev vs Release)](#build-variants-android-dev-vs-release)
- [Cara Menjalankan & Pengujian](#cara-menjalankan--pengujian)

---

## Fitur Utama

### 1. Navigasi Bawah (*Bottom Navigation*)
Antarmuka utama menggunakan `NavigationBar` di bagian bawah (`MainShellScreen`) dengan 4 tab:
- **Beranda** — Buku kas akun aktif, tabel transaksi, tombol aksi, dan ringkasan saldo.
- **Grafik** — Analitik visual arus kas akun aktif.
- **Kategori** — Pengelolaan kategori Uang Masuk dan Uang Keluar.
- **Pengaturan** — Kelola akun, ganti bahasa aplikasi, dan ganti tema tampilan.

### 2. Multi-Akun Keuangan (Buku Kas / Dompet)
- **Tanpa Login/Autentikasi**: Akun berfungsi sebagai pemisah buku kas/dompet (contoh: *Gaji Bulanan*, *Dompet Tunai*, *Rekening BCA*).
- **CRUD Akun Lengkap**: Buat, pilih, ubah nama, dan hapus akun (penghapusan akun otomatis menghapus transaksi di dalamnya secara *cascade*).
- **Saldo Awal Opsional**: Jika diisi saat membuat akun baru, sistem otomatis mencatatnya sebagai 1 transaksi **Uang Masuk** pembuka dengan catatan *"Saldo Awal"* sehingga langsung masuk ke tabel, *Total Uang Masuk*, dan *Saldo*.

### 3. Beranda & Buku Kas (*Ledger*)
- **Header Ringkas**: Menampilkan *pill selector* untuk ganti/kelola akun aktif dan tombol cepat **Ekspor PDF**.
- **Tabel 3 Kolom (`Tanggal | Uang Masuk | Uang Keluar`)**:
  - Format nominal bilangan bulat Rupiah dengan pemisah ribuan titik (contoh: `Rp.2.474.722`).
  - Setiap baris menampilkan tanggal, titik warna kategori, nama kategori, dan cuplikan catatan.
  - Mengetuk baris transaksi membuka *bottom sheet* **Rincian Transaksi** dengan tombol **Ubah** dan **Hapus**.
- **Tombol Aksi di Zona Jempol**: Tombol **Uang Masuk** dan **Uang Keluar** berdesain *soft-tinted pills* tepat di atas panel ringkasan agar mudah dijangkau satu tangan.
- **Panel Ringkasan Bawah**: Selalu tampil di bagian bawah Beranda untuk memantau **Total Uang Masuk**, **Total Uang Keluar**, dan **Saldo** (`Total Uang Masuk - Total Uang Keluar`).

### 4. Form Tambah & Ubah Transaksi (*Compact*)
- **Switch Tab**: Berpindah cepat antara tab **Uang Masuk** dan **Uang Keluar** dalam satu layar.
- **Input Lengkap & Ringkas**:
  - **Tanggal** (*Date Picker*, default hari ini).
  - **Total Uang** (*RupiahInputFormatter* dengan pemisah ribuan otomatis saat mengetik).
  - **Kategori** (otomatis menyesuaikan tab aktif + tombol **+ Tambah** kategori manual langsung dari form).
  - **Catatan** (opsional, maks 250 karakter).
- **Alur Simpan Cepat**:
  - **Simpan & Lanjut**: Menyimpan ke database lalu mengosongkan nominal & catatan untuk langsung input transaksi berikutnya.
  - **Simpan & Keluar**: Menyimpan transaksi dan kembali ke Beranda.
  - **Mode Ubah**: Mendukung pengubahan seluruh field (termasuk pindah jenis Uang Masuk ↔ Uang Keluar) serta penghapusan transaksi.

### 5. Manajemen Kategori (Bawaan & Manual)
- **Kategori Bawaan (*Seeded*)**:
  - *Uang Masuk*: Gaji, Bonus, Usaha / Sampingan, Investasi, **Lainnya**.
  - *Uang Keluar*: Makan & Minum, Transportasi, Tagihan & Utilitas, Belanja, Kesehatan, Hiburan, **Lainnya**.
- **Tab Geser Halus**: Menggunakan `AutomaticKeepAliveClientMixin`, `PageStorageKey`, serta pill tab beranimasi warna yang halus saat digeser.
- **Aturan Hapus Aman**: Kategori bawaan **Lainnya** dilindungi dari penghapusan. Jika kategori kustom yang sudah pernah dipakai dihapus, seluruh transaksi terkait otomatis dipindahkan ke **Lainnya** dalam satu transaksi database atomik tanpa menghapus riwayat transaksi pengguna.

### 6. Grafik Keuangan (*Charts*)
Menampilkan analisis untuk akun aktif dengan pilihan rentang waktu:
- **Keseluruhan** (*All Time*) — perbandingan bulanan (hingga 6 bulan terakhir) & total akumulasi.
- **Mingguan** (*Weekly*, Senin–Minggu) — perbandingan harian beserta navigasi minggu sebelumnya/berikutnya.
- **Bulanan** (*Monthly*) — perbandingan mingguan (`M1`–`M5`) beserta navigasi bulan sebelumnya/berikutnya.
- Dilengkapi **Donut Chart per Kategori** (bisa toggle Uang Keluar / Uang Masuk) dan **Bar Chart Uang Masuk vs Uang Keluar**.

### 7. Ekspor PDF ke Folder Manual
- **Pilihan Periode Laporan**: *Keseluruhan*, *Bulanan*, atau *Rentang Tanggal Kustom*.
- **Simpan Manual ke Folder**: Menggunakan **Android Storage Access Framework (SAF)** via `FilePicker.saveFile` sehingga pengguna bebas memilih folder tujuan dan nama file (default: `NafasGaji_<NamaAkun>_<YYYYMMDD>.pdf`) tanpa perlu izin penyimpanan legacy.
- **Pratinjau & Cetak**: Tersedia juga dialog pratinjau/cetak bawaan melalui `printing`.
- Bahasa isi laporan PDF otomatis mengikuti bahasa aktif aplikasi.

### 8. Dwibahasa (ID / EN) & Toggle Tema
- **Bahasa Default**: **Bahasa Indonesia (`id`)** penuh, dapat diubah secara instan ke **Bahasa Inggris (`en`)** dari tab Pengaturan (termasuk penerjemahan otomatis kategori bawaan).
- **Tema Tampilan**: Mendukung switch antara **Mode Terang** (*Light Mode*) dan **Mode Gelap** (*Dark Mode*), tersimpan lokal di `SharedPreferences`.

---

## Arsitektur & Tech Stack

Aplikasi menerapkan pola **MVVM + Repository Pattern** untuk memisahkan UI, state/logika presentasi, domain, dan sumber data:

```text
Views (Flutter Widgets)
   │  watch / read
   ▼
ViewModels & Providers (Riverpod Notifier / StreamProvider)
   │  depends on abstract interfaces
   ▼
Domain Repositories (AccountRepository, CategoryRepository, TransactionRepository)
   │  implemented by
   ▼
Data Sources & Services (Drift SQLite + SharedPreferences + PdfExportService)
```

### Paket Utama (`pubspec.yaml`)
| Kebutuhan | Paket | Versi / Constraint |
| :--- | :--- | :--- |
| **SDK & UI** | Flutter Material 3 (`sdk: ^3.10.7`) | Flutter `3.38.7` |
| **State Management & DI** | `flutter_riverpod` | `^3.3.2` |
| **Local Database** | `drift`, `drift_flutter` | `>=2.30.0 <2.35.0`, `^0.2.8` |
| **Code Generation** | `drift_dev`, `build_runner` | `>=2.30.0 <2.34.6`, `^2.4.15` |
| **UUID Generator** | `uuid` | `^4.7.0` |
| **Preferences** | `shared_preferences` | `^2.5.5` |
| **Localization** | `flutter_localizations`, `intl` | SDK Flutter, `0.20.2` |
| **Charts** | `fl_chart` | `^1.3.2` |
| **PDF & File Picker** | `pdf`, `printing`, `file_picker` | `^3.12.0`, `^5.14.3`, `^13.6.0` |

> **Catatan Dependency Override**: `pubspec.yaml` menyertakan override `image: ">=4.5.0 <4.10.0"` agar kompatibel dengan `pdf 3.12.0` dan `archive 4.0.9` pada Dart `3.10.7`.

---

## Struktur Proyek

```text
lib/
├── main.dart                                   # Entry point, init locale date formatting & SharedPreferences
├── app.dart                                    # Root MaterialApp (tema, locale, AppLocalizations)
├── l10n/
│   ├── app_id.arb                              # Kamus Bahasa Indonesia (template default)
│   ├── app_en.arb                              # Kamus Bahasa Inggris
│   └── app_localizations*.dart                 # Hasil generate flutter gen-l10n
├── core/
│   ├── providers/app_providers.dart            # Provider DI (DB, repositories, services)
│   ├── theme/app_theme.dart                    # AppTheme Light/Dark & FinancialColors extension
│   └── utils/
│       ├── category_localizer.dart             # Penerjemah kategori bawaan (ID ↔ EN)
│       ├── currency_formatter.dart             # Format Rp.2.474.722 & RupiahInputFormatter
│       └── date_formatter.dart                 # Helper tanggal & rentang minggu/bulan
├── domain/
│   ├── models/                                 # AccountModel, CategoryModel, TransactionModel, ChartModels
│   └── repositories/                           # Kontrak abstrak repository (backend-agnostic)
├── data/
│   ├── local/
│   │   ├── app_database.dart                   # Skema Drift, PRAGMA foreign_keys, seed kategori
│   │   └── app_database.g.dart                 # Generated Drift database code
│   ├── repositories/                           # Implementasi DriftAccount/Category/TransactionRepository
│   └── services/
│       ├── pdf_export_service.dart             # Generator PDF multi-halaman & Android SAF saveFile
│       └── preferences_service.dart            # Persistensi bahasa, tema, dan akun aktif
└── ui/features/
    ├── shell/                                  # MainShellScreen (Bottom Navigation) & AccountHeaderPill
    ├── accounts/                               # AccountsViewModel, AccountFormDialog, AccountSelectorSheet
    ├── ledger/                                 # LedgerScreen, LedgerTable, StickySummaryBar, TransactionDetailSheet
    ├── transactions/                           # TransactionFormViewModel & TransactionFormScreen
    ├── categories/                             # CategoriesViewModel, CategoriesScreen, CategoryFormDialog
    ├── charts/                                 # ChartViewModel & ChartScreen
    ├── pdf_export/                             # PdfExportViewModel & PdfExportDialog
    └── settings/                               # SettingsViewModel & SettingsScreen

test/
├── currency_and_chart_test.dart                # Unit test CurrencyFormatter & agregasi ChartViewModel
├── drift_repositories_test.dart                # Integration test Drift in-memory (seed, saldo awal, reassign kategori, edit, cascade)
└── widget_test.dart                            # End-to-end widget test Bottom Navigation, form, bahasa & tema
```

---

## Skema Database Lokal (Drift)

Database lokal disimpan di `nafas_gaji_db` dengan `PRAGMA foreign_keys = ON`. Setiap tabel sudah dilengkapi kolom `uuid` (UUID v4) dan timestamp UTC agar mudah dipetakan saat nanti disinkronkan ke **MySQL** atau **PostgreSQL**:

| Tabel | Kolom Utama | Keterangan |
| :--- | :--- | :--- |
| **`accounts`** | `id`, `uuid`, `name`, `created_at`, `updated_at` | Menyimpan daftar akun uang / dompet. |
| **`categories`** | `id`, `uuid`, `name`, `type`, `color_value`, `is_system_fallback`, `created_at`, `updated_at` | Kategori `cash_in` / `cash_out`; `is_system_fallback = true` untuk kategori *"Lainnya"*. |
| **`transactions`** | `id`, `uuid`, `account_id` (FK cascade), `category_id` (FK restrict), `type`, `amount` (Int64), `date`, `notes`, `created_at`, `updated_at` | Nominal Rupiah bulat disimpan sebagai integer 64-bit (`BIGINT`-ready). |

---

## Build Variants Android (Dev vs Release)

Konfigurasi di `android/app/build.gradle.kts` dan `android/app/src/main/AndroidManifest.xml` memisahkan ID aplikasi debug dan release agar proses testing lewat `flutter run` **tidak menimpa** aplikasi versi produksi/lama di HP Anda:

| Mode Build | `applicationId` | Nama Aplikasi di Launcher |
| :--- | :--- | :--- |
| **Debug (`flutter run`)** | `com.nafasgaji.nafas_gaji.dev` | `NafasGaji Dev` |
| **Release (`flutter build apk --release`)** | `com.nafasgaji.nafas_gaji` | `NafasGaji` |

---

## Cara Menjalankan & Pengujian

### 1. Persiapan & Generate Kode
```bash
flutter pub get
flutter gen-l10n
dart run build_runner build --force-jit
```
*(Catatan: pada Dart `3.10.7`, gunakan flag `--force-jit` saat menjalankan `build_runner` agar kompilasi builder berjalan lancar.)*

### 2. Analisis Statis & Pengujian
```bash
flutter analyze
flutter test
```

### 3. Menjalankan & Build Android
```bash
# Jalankan versi Dev (terpisah dari versi Release)
flutter run

# Build APK Release
flutter build apk --release
```
Output APK release tersedia di `build/app/outputs/flutter-apk/app-release.apk`.
