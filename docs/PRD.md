# Product Requirements Document (PRD) — NafasGaji

| Metadata | Detail |
| :--- | :--- |
| **Nama Produk** | NafasGaji (Aplikasi Manajemen Keuangan Pribadi) |
| **Platform Target** | Flutter — **Android** (prioritas v1.0) |
| **Versi Dokumen** | v1.2 (UI Redesign, Bottom Navigation & Full Indonesian Localization) |
| **Tanggal** | 11 Desember 2026 |
| **Mode Data** | 100% Offline / Local-First dengan **Drift (SQLite)**, arsitektur siap ekspansi ke backend MySQL / PostgreSQL |

---

## 1. Ringkasan Eksekutif & Tujuan Produk

**NafasGaji** adalah aplikasi pencatatan dan manajemen keuangan pribadi berbasis Flutter untuk Android yang ringan, ringkas, dan sepenuhnya bekerja secara lokal tanpa autentikasi. Pengguna dapat memisahkan pengelolaan uang ke dalam beberapa **Akun** (buku kas/dompet seperti *Gaji Bulanan*, *Kas Harian*, *Tabungan*, *Dompet*), mencatat **Uang Masuk** dan **Uang Keluar** lengkap dengan **Kategori** kustom, mengubah atau menghapus tiap transaksi, memantau grafik arus kas, serta mengekspor laporan **PDF** ke folder pilihan pengguna.

### Tujuan Utama
1. Menyajikan antarmuka yang modern, ringkas (*compact*), dan nyaman dinavigasi menggunakan **Bottom Navigation** (`Beranda`, `Grafik`, `Kategori`, `Pengaturan`).
2. Memudahkan pencatatan arus kas harian secara cepat lewat form yang proporsional (*Simpan & Lanjut* dan *Simpan & Keluar*) serta dukungan ubah/hapus transaksi.
3. Memberikan visibilitas instan atas **Total Uang Masuk**, **Total Uang Keluar**, dan **Saldo** per akun dalam format bilangan bulat Rupiah (`Rp.2.474.722`).
4. Mendukung lokalisasi penuh (**Bahasa Indonesia** alami sebagai default, dapat diubah ke **Bahasa Inggris**) serta toggle **Mode Terang / Mode Gelap**.
5. Merancang skema database **Drift** dan layer **Repository** agar siap jika di masa depan dibutuhkan integrasi ke server (**MySQL** / **PostgreSQL**).

---

## 2. Ruang Lingkup Fitur (Scope)

### In-Scope (MVP v1.2)
- **Bottom Navigation Bar** dengan 4 menu utama: **Beranda**, **Grafik**, **Kategori**, dan **Pengaturan**.
- Manajemen multi-akun uang (CRUD akun, tanpa autentikasi) dengan **Saldo Awal opsional** yang otomatis dicatat sebagai **Uang Masuk**.
- Halaman **Beranda** yang rapi: pemilih Akun aktif & tombol Ekspor PDF di header, tabel 3 kolom `Tanggal | Uang Masuk | Uang Keluar` sebagai fokus utama, tombol aksi **Uang Masuk** & **Uang Keluar** di zona jempol bagian bawah, serta panel ringkasan saldo (`Total Uang Masuk`, `Total Uang Keluar`, `Saldo`).
- **Ubah & Hapus pada setiap transaksi** melalui detail baris transaksi.
- Form **Tambah / Ubah Transaksi** yang ringkas (*compact*) dengan *switch tab* (`Uang Masuk` | `Uang Keluar`), pemilih tanggal, input nominal Rupiah otomatis, pemilih kategori + tambah kategori cepat, dan catatan singkat.
- Manajemen **Kategori** bawaan & manual tersimpan di database Drift (dengan pengalihan otomatis ke kategori *"Lainnya"* jika kategori terpakai dihapus).
- Visualisasi **Grafik** per akun (**Keseluruhan**, **Mingguan**, **Bulanan**).
- Ekspor & simpan laporan **PDF** secara manual ke folder pilihan pengguna (Android SAF) + opsi Pratinjau/Cetak.
- Pengaturan **Bahasa** (Default: **Bahasa Indonesia** penuh, Switch: **English**) & **Mode Terang / Mode Gelap**.

### Out-of-Scope
- Fitur aksesibilitas khusus (TalkBack custom semantics / high-contrast mode khusus).
- Backend server, login/register, dan cloud sync (namun skema data & repository sudah disiapkan).
- Multi-currency conversion & transaksi berulang otomatis.

---

## 3. Struktur Navigasi & Alur Pengguna

```mermaid
flowchart TD
    A["Buka Aplikasi NafasGaji"] --> B["Main Shell (Bottom Navigation)"]
    B --> T1["Tab 1: Beranda"]
    B --> T2["Tab 2: Grafik"]
    B --> T3["Tab 3: Kategori"]
    B --> T4["Tab 4: Pengaturan"]

    T1 --> C{"Sudah ada Akun?"}
    C -- "Belum" --> D["Buat Akun Pertama (+ Opsional Saldo Awal)"]
    D --> E["Tampilan Buku Kas Akun Aktif"]
    C -- "Sudah" --> E

    E --> F["Tombol Uang Masuk / Uang Keluar"]
    E --> G["Ketuk Baris Tabel -> Detail (Ubah / Hapus)"]
    E --> H["Ikon PDF -> Ekspor PDF ke Folder Manual"]

    F --> I["Form Transaksi Ringkas (Tab Uang Masuk | Uang Keluar)"]
    I --> J{"Pilih Aksi Simpan"}
    J -- "Simpan & Lanjut" --> K["Simpan ke Drift DB & Reset Nominal/Catatan"]
    K --> I
    J -- "Simpan & Keluar" --> E
```

---

## 4. Kebutuhan Fungsional (Functional Requirements)

### 4.1. Navigasi Utama (Bottom Navigation)
Aplikasi menggunakan `NavigationBar` di bagian bawah dengan 4 tab:
1. **Beranda** (*Home*): Buku kas akun aktif, tombol Uang Masuk/Uang Keluar, tabel transaksi, dan ringkasan saldo.
2. **Grafik** (*Charts*): Visualisasi kategori & perbandingan Uang Masuk vs Uang Keluar (Keseluruhan, Mingguan, Bulanan).
3. **Kategori** (*Categories*): Kelola daftar kategori Uang Masuk & Uang Keluar secara langsung.
4. **Pengaturan** (*Settings*): Kelola Akun, ganti Bahasa (Indonesia / Inggris), dan ganti Tema (Terang / Gelap).

---

### 4.2. Manajemen Akun (Buku Kas / Dompet)
- **FR-ACC-01 — Pemilih Akun**: Ditampilkan sebagai *pill selector* ringkas di AppBar pada tab Beranda & Grafik, serta dapat dikelola dari menu Pengaturan.
- **FR-ACC-02 — Tambah Akun & Saldo Awal Opsional**:
  - Input **Nama Akun** (wajib, maks 50 karakter) dan **Saldo Awal** (opsional, Rupiah bulat `>= 0`).
  - Bila Saldo Awal `> 0`, otomatis tercatat sebagai transaksi **Uang Masuk** awal pada akun tersebut dengan catatan *"Saldo Awal"* / *"Initial Balance"*.
- **FR-ACC-03 — Ubah & Hapus Akun**: Mendukung ubah nama akun dan hapus akun dengan konfirmasi penghapusan seluruh transaksi terkait.

---

### 4.3. Tab Beranda (Buku Kas & Tabel Transaksi)
- **FR-HOM-01 — Header Ringkas**:
  - Kiri: Pemilih Akun aktif (`[Nama Akun ▾]`).
  - Kanan: Tombol **Ekspor PDF** (dan tambah akun cepat bila diperlukan).
- **FR-HOM-02 — Baris Tombol Aksi (Zona Jempol Bawah)**:
  - Dua tombol bernuansa lembut (*soft-tinted pills*) di atas panel ringkasan (`Uang Masuk` dan `Uang Keluar`) yang langsung membuka form transaksi sesuai tab yang dipilih.
- **FR-HOM-03 — Tabel Transaksi (`Tanggal`, `Uang Masuk`, `Uang Keluar`)**:
  - Header tabel 3 kolom yang bersih dan rata proporsional:
    1. **Tanggal**: Tanggal singkat (`11 Des 2026`) disertai indikator titik warna kategori, nama kategori, dan cuplikan catatan dalam 1 baris ringkas di bawahnya.
    2. **Uang Masuk**: Nominal hijau (`Rp.2.474.722`) atau `-`.
    3. **Uang Keluar**: Nominal merah (`Rp.45.000`) atau `-`.
  - Ketuk baris mana pun untuk membuka *bottom sheet* **Detail Transaksi** berisi informasi lengkap serta tombol **Ubah** dan **Hapus**.
- **FR-HOM-04 — Panel Ringkasan Bawah**:
  - Terletak tetap di bagian bawah area Beranda (tepat di atas Bottom Navigation), menampilkan:
    - **Total Uang Masuk**
    - **Total Uang Keluar**
    - **Saldo** (`Total Uang Masuk - Total Uang Keluar`)

---

### 4.4. Form Tambah & Ubah Transaksi (Desain Compact)
- **FR-TRX-01 — Switch Tab Ringkas**:
  - Segmented tab bar kompak di bagian atas form: **Uang Masuk** (`Cash In`) | **Uang Keluar** (`Cash Out`).
- **FR-TRX-02 — Kolom Input Proporsional**:
  - Seluruh input menggunakan kerapatan kompak (*compact padding & typography*) agar seluruh form langsung terlihat nyaman dalam satu layar tanpa terlihat raksasa:
    1. **Tanggal**: Pemilih tanggal satu baris (default hari ini).
    2. **Total Uang**: Input angka bulat Rupiah dengan prefix `Rp.` dan pemisah ribuan otomatis (`2.474.722`).
    3. **Kategori**: Dropdown kompak sesuai tipe aktif + tombol tambah kategori manual berukuran serasi.
    4. **Catatan**: Input teks ringkas (1–2 baris, opsional) tanpa penghitung karakter yang memakan ruang.
- **FR-TRX-03 — Tombol Simpan**:
  - Mode Tambah: **Simpan & Lanjut** (*Save & Continue*) dan **Simpan & Keluar** (*Save & Exit*).
  - Mode Ubah: **Simpan Perubahan** (*Save Changes*) serta tombol ikon **Hapus** di AppBar.

---

### 4.5. Tab Kategori (Bawaan & Manual)
- **FR-CAT-01 — Kategori Bawaan**:
  - *Uang Masuk*: Gaji, Bonus, Usaha / Sampingan, Investasi, **Lainnya** *(fallback)*.
  - *Uang Keluar*: Makan & Minum, Transportasi, Tagihan & Utilitas, Belanja, Kesehatan, Hiburan, **Lainnya** *(fallback)*.
- **FR-CAT-02 — CRUD Manual & Aturan Hapus Aman**:
  - Pengguna dapat menambah, mengubah nama/warna, dan menghapus kategori custom di database Drift.
  - Kategori fallback **Lainnya** tidak dapat dihapus. Jika kategori yang sudah dipakai transaksi dihapus, seluruh transaksi terkait otomatis dipindahkan ke **Lainnya** tanpa menghapus transaksinya.

---

### 4.6. Tab Grafik (Keseluruhan, Mingguan, Bulanan)
- **FR-CHR-01 — Filter Periode**: **Keseluruhan** (*All Time*), **Mingguan** (*Weekly*), dan **Bulanan** (*Monthly*) lengkap dengan navigasi periode sebelumnya/berikutnya.
- **FR-CHR-02 — Visualisasi**:
  - Ringkasan kartu Total Uang Masuk, Total Uang Keluar, dan Saldo pada periode terpilih.
  - **Donut Chart Per Kategori** (toggle Uang Keluar / Uang Masuk) beserta daftar rincian nominal & persentase.
  - **Bar Chart Perbandingan** Uang Masuk vs Uang Keluar.

---

### 4.7. Ekspor PDF ke Folder Pilihan Manual
- **FR-PDF-01 — Pilihan Periode**: Keseluruhan, Bulanan, atau Rentang Tanggal Kustom.
- **FR-PDF-02 — Simpan Manual & Cetak**: Menghasilkan tabel PDF A4 multi-halaman sesuai bahasa aktif, disimpan manual ke folder pilihan pengguna melalui Android SAF (`FilePicker.saveFile`), atau dibuka lewat dialog Pratinjau/Cetak.

---

### 4.8. Lokalisasi Penuh (ID / EN) & Tema
- **FR-LOC-01 — Bahasa Indonesia Alami & Bahasa Inggris**:
  - Default **Bahasa Indonesia (`id`)** menggunakan istilah Bahasa Indonesia yang wajar dan konsisten (*Uang Masuk*, *Uang Keluar*, *Total Uang Masuk*, *Total Uang Keluar*, *Saldo*, *Ubah*, *Simpan & Lanjut*, *Simpan & Keluar*).
  - Dapat diganti secara instan ke **Bahasa Inggris (`en`)** (*Cash In*, *Cash Out*, *Total Cash In*, *Total Cash Out*, *Balance*, *Edit*, *Save & Continue*, *Save & Exit*).
- **FR-THM-01 — Tema Tampilan**: Toggle **Mode Terang** dan **Mode Gelap** tersimpan di `SharedPreferences`.

---

## 5. Wireframe Konseptual (Tata Letak Baru)

```text
+----------------------------------------------------+
| [Dompet: Gaji Bulanan v]                     [PDF] |
+----------------------------------------------------+
| Tanggal           | Uang Masuk     | Uang Keluar   |
+-------------------+----------------+---------------+
| 11 Des 2026       | Rp.2.474.722   | -             |
| • Gaji            |                |               |
+-------------------+----------------+---------------+
| 11 Des 2026       | -              | Rp.45.000     |
| • Makan & Minum   |                |               |
+-------------------+----------------+---------------+
|       (Ketuk baris untuk Detail / Ubah / Hapus)    |
+----------------------------------------------------+
|  [ ↓ Uang Masuk ]            [ ↑ Uang Keluar ]     |
+====================================================+
| Total Uang Masuk  | Total Uang Keluar | Saldo      |
| Rp.2.474.722      | Rp.45.000         | Rp.2.429.722|
+====================================================+
|  [Beranda]     [Grafik]    [Kategori]  [Pengaturan]|
+----------------------------------------------------+
```

---

## 6. Model Data & Arsitektur Teknis

- **Arsitektur**: MVVM + Riverpod (`Notifier`, `StreamProvider`) + Abstract Repository Pattern.
- **Database Lokal**: **Drift (SQLite)** dengan tabel `Accounts`, `Categories`, `Transactions` (dilengkapi `uuid` UUID v4, `amount` integer 64-bit, `created_at`, `updated_at` agar siap integrasi ke **MySQL / PostgreSQL**).
