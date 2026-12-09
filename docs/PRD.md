# Product Requirements Document (PRD) — NafasGaji

| Metadata | Detail |
| :--- | :--- |
| **Nama Produk** | NafasGaji (Aplikasi Manajemen Keuangan Pribadi) |
| **Platform Target** | Flutter — **Android** (prioritas v1.0) |
| **Versi Dokumen** | v1.1 (Updated & Approved Decisions) |
| **Tanggal** | 9 Desember 2026 |
| **Mode Data** | 100% Offline / Local-First dengan **Drift (SQLite)**, arsitektur siap ekspansi ke backend MySQL / PostgreSQL |

---

## 1. Ringkasan Eksekutif & Tujuan Produk

**NafasGaji** adalah aplikasi pencatatan dan manajemen keuangan pribadi berbasis Flutter untuk Android yang ringan, cepat, dan sepenuhnya bekerja secara lokal tanpa proses autentikasi. Pengguna dapat memisahkan pengelolaan uang ke dalam beberapa **Account** (akun uang / buku kas seperti *Gaji Bulanan*, *Kas Harian*, *Tabungan*, *Dompet*), mencatat pemasukan (**Cash In**) dan pengeluaran (**Cash Out**) lengkap dengan **Kategori** yang bisa ditambah/dihapus sendiri, mengedit tiap transaksi, memantau grafik arus kas (**Chart**), serta mengekspor laporan ke **PDF** yang disimpan manual ke folder pilihan pengguna.

### Tujuan Utama
1. Memudahkan pencatatan arus kas harian secara cepat lewat alur input beruntun (*Save & Continue* dan *Save & Exit*) serta dukungan penuh edit/hapus transaksi.
2. Memberikan visibilitas instan atas **Total Cash In**, **Total Cash Out**, dan **Balance** per akun dalam format bilangan bulat Rupiah (`Rp.2.474.722`).
3. Membantu pengguna menganalisis pola keuangan lewat grafik lintas rentang waktu (**Keseluruhan**, **Mingguan**, **Bulanan**).
4. Mendukung **Aksesibilitas** (screen reader, kontras warna, skala teks) dan dwibahasa (**Indonesia** sebagai default, dapat diubah ke **Inggris**).
5. Merancang skema database **Drift** dan layer **Repository** yang bersih sehingga jika di masa depan dibutuhkan sinkronisasi ke server (**MySQL** / **PostgreSQL**), integrasi dapat dilakukan tanpa merombak lapisan UI maupun logika bisnis.

---

## 2. Target Pengguna & Batasan Ruang Lingkup

### Target Pengguna
- Individu / pekerja / mahasiswa pengguna Android yang ingin memisahkan dan memantau arus kas per pos/akun secara praktis tanpa harus login.

### In-Scope (MVP v1.0)
- Manajemen multi-account (CRUD akun keuangan, tanpa autentikasi) dengan **Saldo Awal opsional** yang otomatis dicatat sebagai **Cash In**.
- Pencatatan transaksi Cash In & Cash Out via layar bertab (*switch tab*).
- **Edit & Hapus pada setiap transaksi**.
- Kategori bawaan & tambah/hapus/edit kategori manual tersimpan di database Drift (dengan fallback aman ke kategori *"Lainnya"* saat kategori terpakai dihapus).
- Tampilan tabel `Date | Cash In | Cash Out` dengan *sticky summary bar* di bagian paling bawah (`Total Cash In`, `Total Cash Out`, `Balance`).
- Visualisasi Chart per account (**Keseluruhan**, **Mingguan**, **Bulanan**).
- Ekspor & simpan laporan PDF secara manual ke folder yang dipilih pengguna.
- Pengaturan Bahasa (Default: **Indonesia**, Switch: **Inggris**), **Toggle Tema Light / Dark Mode**, & standar aksesibilitas Flutter.

### Out-of-Scope (Fase Berikutnya / v2.0+)
- Backend server, autentikasi user, dan cloud sync ke MySQL / PostgreSQL (namun arsitektur & skema data sudah disiapkan sejak v1.0).
- Platform iOS / Windows Desktop / Web.
- Format desimal / multi-currency conversion.
- Transfer antar-account otomatis dan transaksi berulang (*recurring*).

---

## 3. Alur Pengguna (User Flow)

```mermaid
flowchart TD
    A["Buka Aplikasi NafasGaji"] --> B{"Sudah ada Account?"}
    B -- "Belum" --> C["Modal Buat Account Pertama (+ Opsional Saldo Awal)"]
    C --> D["Dashboard Ledger Account Aktif"]
    B -- "Sudah" --> D

    D --> E["Switch / Kelola Account"]
    D --> F["Klik Tombol Cash In / Cash Out"]
    D --> G["Tap Baris Transaksi (Detail / Edit / Hapus)"]
    D --> H["Buka Halaman Chart"]
    D --> I["Ekspor PDF ke Folder Manual"]
    D --> J["Pengaturan (Bahasa ID/EN & Kelola Kategori)"]

    F --> K["Form Transaksi (Tab Cash In / Cash Out)"]
    K --> L["Input Tanggal, Nominal Rp, Kategori (+Add Manual), Notes"]
    L --> M{"Pilih Aksi Simpan"}
    M -- "Save & Continue" --> N["Simpan ke Drift DB & Reset Form"]
    N --> K
    M -- "Save & Exit" --> D
```

---

## 4. Kebutuhan Fungsional (Functional Requirements)

### 4.1. Manajemen Account (Buku Kas / Akun Uang)
> [!NOTE]
> "Account" merujuk pada **akun uang / buku kas** (misal: *Gaji Bulanan*, *Dompet Tunai*, *Rekening BCA*), bukan akun login/autentikasi.

- **FR-ACC-01 — Daftar & Pemilih Account**: Pengguna dapat melihat daftar seluruh account (via pemilih di AppBar / BottomSheet / Drawer) beserta saldo masing-masing, lalu berpindah account aktif kapan saja.
- **FR-ACC-02 — Tambah Account & Saldo Awal Opsional**:
  - Field **Nama Account** (wajib, trimmed, maks 50 karakter).
  - Field **Saldo Awal / Initial Balance** (opsional, bilangan bulat Rupiah `>= 0`).
  - **Aturan Saldo Awal**: Apabila pengguna mengisi Saldo Awal `> 0`, sistem secara otomatis membuat 1 transaksi **Cash In** pada account baru tersebut (tanggal hari ini, nominal sebesar saldo awal, kategori *"Lainnya / Others"* atau *"Saldo Awal"*, notes *"Saldo Awal"* / *"Initial Balance"*). Dengan demikian, saldo awal langsung tercatat di tabel transaksi, **Total Cash In**, dan **Balance**, serta tetap dapat diedit/dihapus seperti transaksi biasa.
- **FR-ACC-03 — Ubah & Hapus Account**:
  - Pengguna dapat mengganti nama account.
  - Pengguna dapat menghapus account dengan dialog konfirmasi eksplisit (peringatan bahwa seluruh transaksi di dalam account tersebut akan ikut terhapus secara permanen).
- **FR-ACC-04 — Onboarding Empty State**: Jika belum ada account saat pertama kali dibuka, tampilkan tampilan untuk membuat account pertama lengkap dengan opsi Saldo Awal.

---

### 4.2. Halaman Utama / Ledger Transaksi
Halaman utama menampilkan data untuk **Account yang sedang dipilih**.

- **FR-LED-01 — Header & Aksi Cepat**:
  - Menampilkan **Nama Account aktif** (ketuk untuk switch/kelola account).
  - Tombol ikon ke **Chart**, **Print / Export PDF**, dan **Settings (Bahasa & Kategori)**.
- **FR-LED-02 — Tombol Cash In & Cash Out**:
  - Dua tombol aksi utama yang jelas dan kontras:
    - Tombol **Cash In** → membuka layar input transaksi langsung pada tab **Cash In**.
    - Tombol **Cash Out** → membuka layar input transaksi langsung pada tab **Cash Out**.
- **FR-LED-03 — Tabel Transaksi (`Date`, `Cash In`, `Cash Out`)**:
  - Menampilkan 3 kolom utama:
    1. **Date** (Tanggal transaksi, misal `09 Des 2026` + sub-info kecil berupa **Kategori** dan cuplikan **Notes**).
    2. **Cash In** (Nominal format bulat Rupiah seperti `Rp.2.474.722` jika Cash In, atau `-` jika Cash Out).
    3. **Cash Out** (Nominal format bulat Rupiah seperti `Rp.45.000` jika Cash Out, atau `-` jika Cash In).
  - Diurutkan default berdasarkan tanggal terbaru (terbaru di atas).
- **FR-LED-04 — Edit & Hapus Tiap Transaksi**:
  - Setiap baris transaksi di tabel dapat diketuk (atau dilengkapi aksi cepat) untuk melihat detail transaksi dan memilih **Edit** atau **Hapus**.
  - Memilih **Edit** membuka layar form transaksi dengan seluruh data terisi (Tab Cash In/Cash Out, Tanggal, Nominal, Kategori, Notes) yang bisa diubah dan disimpan kembali ke database.
  - Memilih **Hapus** menampilkan dialog konfirmasi sebelum menghapus transaksi dan langsung memperbarui tabel serta ringkasan saldo.
- **FR-LED-05 — Bagian Paling Bawah (Sticky Summary Bar)**:
  - Tersemat (*pinned*) di bagian paling bawah layar agar selalu terlihat saat tabel di-scroll.
  - Menampilkan 3 metrik utama dari account aktif:
    - **Total Cash In**
    - **Total Cash Out**
    - **Balance** (`Total Cash In - Total Cash Out`; mendukung tampilan minus `-Rp.xxx.xxx` bila pengeluaran lebih besar dari pemasukan).

---

### 4.3. Form Input & Edit Transaksi (Cash In & Cash Out)
- **FR-TRX-01 — Switch Tab Cash In / Cash Out**:
  - Satu layar form dengan **Switch Tab** di bagian atas (`Cash In` | `Cash Out`).
  - Berpindah tab mengubah warna aksen/indikator tipe dan memuat daftar **Kategori** sesuai tipe tab aktif. Nilai tanggal, nominal, dan notes yang sedang diketik tetap dipertahankan (hanya pilihan kategori yang di-reset jika tipe berubah).
- **FR-TRX-02 — Field Input**:
  1. **Date (Tanggal)**: Date Picker, default hari ini.
  2. **Total Uang (Amount)**: Input angka bulat Rupiah dengan pemformatan otomatis pemisah ribuan titik (contoh tampilan: `Rp.2.474.722`), validasi wajib diisi dan harus `> 0`.
  3. **Kategori**: Dropdown/Selector kategori sesuai tipe aktif + tombol cepat **"+ Tambah Kategori"** untuk menambahkan kategori baru secara manual saat itu juga.
  4. **Notes (Catatan)**: Input teks multiline opsional (maks 250 karakter).
- **FR-TRX-03 — Tombol Simpan (Mode Tambah Baru)**:
  - **Save & Continue**: Validasi → simpan ke Drift DB → tampilkan notifikasi singkat (*"Transaksi tersimpan"*) → reset field Nominal & Notes (Tanggal dan Tab tetap agar input beruntun cepat) supaya pengguna langsung bisa memasukkan transaksi berikutnya.
  - **Save & Exit**: Validasi → simpan ke Drift DB → kembali ke halaman Ledger dengan tabel & summary langsung ter-update.
- **FR-TRX-04 — Tombol Simpan (Mode Edit)**:
  - Pada mode edit transaksi, pengguna dapat mengubah field apa pun (termasuk berpindah tab dari Cash In ke Cash Out atau sebaliknya) lalu menekan **Simpan Perubahan (Save Changes)** atau **Hapus (Delete)**.

---

### 4.4. Manajemen Kategori (Default & Manual)
- **FR-CAT-01 — Penyimpanan & Kategori Bawaan**:
  - Seluruh kategori (bawaan maupun buatan pengguna) tersimpan di tabel `categories` pada database Drift.
  - Setiap kategori terikat pada tipe `cash_in` atau `cash_out`.
  - **Seed Data Kategori Bawaan**:
    - *Cash In*: Gaji (*Salary*), Bonus (*Bonus*), Usaha/Freelance (*Side Income*), Investasi (*Investment*), **Lainnya (*Others*)** *(system fallback)*.
    - *Cash Out*: Makan & Minum (*Food & Drink*), Transportasi (*Transport*), Tagihan & Utilitas (*Bills & Utilities*), Belanja (*Shopping*), Kesehatan (*Health*), Hiburan (*Entertainment*), **Lainnya (*Others*)** *(system fallback)*.
- **FR-CAT-02 — Tambah Kategori Manual**:
  - Pengguna dapat menambahkan kategori baru secara manual (Nama Kategori + opsional warna penanda chart) baik langsung dari form input transaksi maupun dari menu **Kelola Kategori**.
  - Validasi: Tidak boleh kosong dan tidak boleh duplikat (case-insensitive) dalam tipe yang sama.
- **FR-CAT-03 — Edit & Hapus Kategori Manual**:
  - Pengguna dapat mengubah nama atau menghapus kategori yang tersimpan di database.
  - **Aturan Penghapusan Aman**:
    - Kategori sistem fallback **Lainnya / Others** (1 untuk Cash In, 1 untuk Cash Out) tidak dapat dihapus.
    - Apabila pengguna menghapus suatu kategori dan ternyata ada transaksi yang memakai kategori tersebut, maka dalam satu **database transaction** Drift: seluruh transaksi terkait akan di-update kategorinya menjadi **Lainnya / Others** (sesuai tipenya), kemudian kategori tersebut dihapus dari database. **Transaksi pengguna tidak ikut terhapus.**

---

### 4.5. Fitur Chart & Analitik per Account
- **FR-CHR-01 — Cakupan Data**: Menampilkan grafik untuk **Account yang sedang dipilih** (tersedia pemilih cepat di header jika ingin pindah account).
- **FR-CHR-02 — Filter Rentang Waktu**:
  - **Keseluruhan (All Time)**: Agregasi seluruh transaksi pada account.
  - **Mingguan (Weekly)**: Agregasi rentang 1 minggu (Senin–Minggu) dengan navigasi `< Sebelumnya` dan `Berikutnya >`.
  - **Bulanan (Monthly)**: Agregasi 1 bulan kalender dengan navigasi `< Bulan Lalu` dan `Bulan Depan >`.
- **FR-CHR-03 — Jenis Visualisasi**:
  1. **Ringkasan Periode**: Total Cash In, Total Cash Out, dan Balance bersih untuk periode terpilih.
  2. **Komposisi per Kategori (Donut / Pie Chart)**:
     - Toggle antara **Cash Out per Kategori** dan **Cash In per Kategori**.
     - Legenda detail berisi Nama Kategori, Nominal (`Rp.x.xxx.xxx`), dan Persentase (`%`).
  3. **Perbandingan Cash In vs Cash Out (Bar Chart)**:
     - *Mingguan*: Per hari (Sen–Min).
     - *Bulanan*: Per minggu (M1–M5) atau per grup tanggal.
     - *Keseluruhan*: Per bulan.
- **FR-CHR-04 — Empty State**: Menampilkan pesan informatif jika belum ada transaksi pada periode terpilih.

---

### 4.6. Export / Print PDF ke Folder Pilihan Manual (Android)
- **FR-PDF-01 — Opsi Periode Ekspor**:
  - Sebelum generate PDF, tampilkan dialog pemilihan cakupan:
    - Semua Transaksi (*All Time*)
    - Bulanan (pilih bulan & tahun)
    - Rentang Tanggal Kustom (*Start Date* – *End Date*)
- **FR-PDF-02 — Format Laporan PDF**:
  - **Header**: Nama Aplikasi (*NafasGaji*), Nama Account, Periode Laporan, dan Tanggal Cetak.
  - **Tabel Transaksi**: `No`, `Date`, `Category`, `Notes`, `Cash In`, `Cash Out` (mendukung banyak halaman otomatis dengan *repeating header*).
  - **Ringkasan Akhir**: `Total Cash In`, `Total Cash Out`, dan `Balance`.
  - Bahasa label dalam PDF mengikuti bahasa aktif aplikasi (Indonesia / Inggris).
- **FR-PDF-03 — Simpan Manual ke Folder (Android SAF)**:
  - Menggunakan **Android Storage Access Framework (SAF)** (via `file_picker` `saveFile` dengan parameter `bytes` / folder picker) sehingga pengguna bisa memilih folder tujuan dan menamai file secara manual di penyimpanan HP (default nama: `NafasGaji_<NamaAccount>_<YYYYMMDD>.pdf`) tanpa masalah izin storage di Android 11–15+.
  - Setelah tersimpan, tampilkan notifikasi sukses beserta tombol opsional **Buka / Preview / Cetak**.

---

### 4.7. Accessibility & Multi-Bahasa (ID / EN)
- **FR-I18N-01 — Switch Bahasa**:
  - Default bahasa saat pertama install: **Bahasa Indonesia (`id`)**.
  - Dapat diubah ke **Bahasa Inggris (`en`)** secara instan (real-time tanpa restart) melalui menu Pengaturan atau toggle cepat.
  - Preferensi disimpan secara lokal di `shared_preferences`.
  - Format tanggal ikut menyesuaikan locale (`09 Des 2026` vs `09 Dec 2026`).
  - Format uang konsisten bilangan bulat Rupiah (`Rp.2.474.722`).
- **FR-A11Y-01 — Screen Reader & Semantics**:
  - Semua ikon, tombol, tab, baris tabel transaksi, sticky summary, dan legenda chart dilengkapi `Semantics` label deskriptif sesuai bahasa aktif untuk dukungan **Android TalkBack**.
- **FR-A11Y-02 — Kontras & Indikator Non-Warna**:
  - Rasio kontras memenuhi **WCAG 2.1 AA** (minimal 4.5:1 untuk teks normal).
  - Cash In dan Cash Out dibedakan tidak hanya dengan warna, tetapi juga kolom terpisah, label teks, dan ikon/tanda (`+` / panah masuk vs `-` / panah keluar).
- **FR-A11Y-03 — Skalabilitas Teks & Touch Target**:
  - Area sentuh minimum `48x48 dp` untuk setiap tombol/aksi.
  - Layout adaptif terhadap pengaturan ukuran huruf besar (*Font Scaling*) Android tanpa overflow.

---

## 5. Model Data (Drift Schema — Siap Migrasi MySQL / PostgreSQL)

Aplikasi menggunakan **Drift** (SQLite reaktif & type-safe di Flutter). Untuk memudahkan integrasi di masa depan jika naik ke server **MySQL** atau **PostgreSQL**:
- Setiap tabel memiliki kolom `uuid` (`TEXT`, unik, format UUID v4) sebagai *portable primary identifier* lintas klien-server, berdampingan dengan `id` integer lokal.
- Kolom nominal (`amount`) menggunakan **64-bit integer** (`Int64Column` di Drift → `BIGINT` di MySQL/PostgreSQL) agar presisi penuh dan mampu menampung nominal Rupiah besar tanpa error *floating-point*.
- Kolom timestamp (`created_at`, `updated_at`) disimpan konsisten (UTC) untuk kebutuhan audit & sinkronisasi.

```mermaid
erDiagram
    ACCOUNTS ||--o{ TRANSACTIONS : "memiliki"
    CATEGORIES ||--o{ TRANSACTIONS : "mengelompokkan"

    ACCOUNTS {
        int id PK
        string uuid UK "UUID v4 (sync-ready)"
        string name "Nama akun uang"
        datetime created_at
        datetime updated_at
    }

    CATEGORIES {
        int id PK
        string uuid UK "UUID v4 (sync-ready)"
        string name "Nama kategori"
        string type "cash_in | cash_out"
        int color_value "ARGB warna chart"
        boolean is_system_fallback "True hanya utk Lainnya/Others"
        datetime created_at
        datetime updated_at
    }

    TRANSACTIONS {
        int id PK
        string uuid UK "UUID v4 (sync-ready)"
        int account_id FK
        int category_id FK
        string type "cash_in | cash_out"
        bigint amount "Rupiah bulat > 0 (Int64)"
        datetime date "Tanggal transaksi"
        string notes "Catatan transaksi"
        datetime created_at
        datetime updated_at
    }
```

### Arsitektur Repository (Backend-Ready)
```text
UI (Widgets / Screens)
   │
   ▼
State Management / Controllers
   │
   ▼
Abstract Repositories (AccountRepository, TransactionRepository, CategoryRepository)
   ├── [v1.0 Active]  DriftLocalDataSource (SQLite via Drift)
   └── [v2.0 Future]  RemoteApiDataSource (REST/GraphQL -> MySQL / PostgreSQL)
```

---

## 6. Wireframe Konseptual (Layar Utama)

```text
+----------------------------------------------------+
| [Account: Gaji Bulanan v]     [Chart] [PDF] [Gear] |
+----------------------------------------------------+
|  [ + Cash In ]               [ - Cash Out ]        |
+----------------------------------------------------+
| Date            | Cash In        | Cash Out        |
+-----------------+----------------+-----------------+
| 09 Des 2026     | Rp.2.474.722   | -               |
| Gaji • Bulanan  |                |                 |
+-----------------+----------------+-----------------+
| 09 Des 2026     | -              | Rp.45.000       |
| Makan • Siang   |                |                 |
+-----------------+----------------+-----------------+
| 08 Des 2026     | -              | Rp.120.000      |
| Transport • BBM |                |                 |
+-----------------+----------------+-----------------+
|    (Ketuk baris untuk Detail / Edit / Hapus)       |
+====================================================+
| Total Cash In   | Total Cash Out | Balance         |
| Rp.2.474.722    | Rp.165.000     | Rp.2.309.722    |
+====================================================+
```

---

## 7. Tech Stack Flutter (Android)

| Komponen | Paket / Teknologi | Catatan |
| :--- | :--- | :--- |
| **Framework** | Flutter (Material 3, Android target) | Mendukung tema terang/gelap & aksesibilitas. |
| **Local Database** | `drift` + `drift_flutter` (+ `drift_dev` & `build_runner`) | Type-safe SQL, reactive `watch()` streams, transaksi atomik untuk reassign kategori, mudah dipetakan ke MySQL/PostgreSQL. |
| **UUID Generator** | `uuid` | Mengisi kolom `uuid` sync-ready pada tiap record. |
| **Arsitektur & State** | **MVVM + Riverpod** (`flutter_riverpod`) | Pemisahan bersih View, ViewModel (`Notifier` / `AsyncNotifier`), Repository, dan reactive Drift Streams. |
| **Tema Tampilan** | Material 3 — **Light & Dark Mode Toggle** | Dapat di-switch langsung (persisted via `shared_preferences`). |
| **Preferences** | `shared_preferences` | Simpan bahasa aktif (`id`/`en`) dan account terakhir dibuka. |
| **Localization** | `flutter_localizations` + `intl` (`l10n.yaml` + `.arb`) | `app_id.arb` (default) & `app_en.arb`. |
| **Charting** | `fl_chart` | Donut/Pie Chart kategori & Bar Chart perbandingan Cash In vs Cash Out. |
| **PDF Generation** | `pdf` (+ `printing` opsional untuk preview/print) | Multi-page PDF tabel transaksi + ringkasan. |
| **Save PDF to Folder** | `file_picker` (`FilePicker.platform.saveFile`) | Menggunakan Android SAF agar user bisa pilih folder & nama file secara manual. |

---

## 8. Rencana Tahapan Pengembangan (Milestones)

1. **Fase 1 — Setup Proyek, Arsitektur & Database Drift**
   - Inisialisasi project Flutter (`NafasGaji`) target Android, setup `l10n` (ID & EN), konfigurasi Drift database + tabel (`Accounts`, `Categories`, `Transactions`) + seed kategori bawaan + unit test database & repository.
2. **Fase 2 — Manajemen Account & Halaman Ledger**
   - CRUD Account (termasuk opsi Saldo Awal → otomatis transaksi Cash In), tabel `Date | Cash In | Cash Out` format `Rp.x.xxx.xxx`, sticky summary bar (`Total Cash In`, `Total Cash Out`, `Balance`), serta interaksi Detail/Edit/Hapus tiap transaksi.
3. **Fase 3 — Form Transaksi (Switch Tab) & Kategori Manual**
   - Layar Cash In & Cash Out dengan switch tab, date picker, input nominal auto-format titik ribuan, dropdown kategori + tambah kategori manual, tombol **Save & Continue** dan **Save & Exit**, serta mode **Edit Transaksi**.
4. **Fase 4 — Halaman Kelola Kategori & Pengaturan Bahasa**
   - Halaman Kelola Kategori (tambah, edit, hapus dengan auto-reassign transaksi terkait ke *"Lainnya"*), serta switch bahasa Indonesia ↔ Inggris.
5. **Fase 5 — Fitur Chart (Keseluruhan, Mingguan, Bulanan)**
   - Query agregasi Drift per periode & kategori, Donut/Pie Chart kategori, Bar Chart perbandingan Cash In vs Cash Out, dan navigasi periode.
6. **Fase 6 — Export PDF ke Folder Manual & Audit QA/A11y**
   - Generator PDF multi-halaman sesuai locale, simpan manual ke folder via Android SAF, serta pengujian (unit test, widget test, dan audit aksesibilitas Flutter).
