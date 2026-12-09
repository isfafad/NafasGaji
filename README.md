# NafasGaji

Aplikasi manajemen keuangan pribadi offline-first berbasis **Flutter (Android)** menggunakan arsitektur **MVVM + Riverpod** dan database lokal **Drift (SQLite)** yang dirancang siap ekspansi ke server **MySQL / PostgreSQL**.

## Fitur Utama
- **Multi-Account (Akun Uang / Buku Kas)**: Tanpa autentikasi; dukung buat, pilih, ubah, hapus akun, serta **Saldo Awal opsional** yang otomatis dicatat sebagai **Cash In**.
- **Ledger Utama**: Tombol **Cash In** & **Cash Out**, tabel `Date | Cash In | Cash Out` (format Rupiah bulat seperti `Rp.2.474.722`), aksi **Edit & Hapus** pada setiap transaksi, serta **Sticky Summary Bar** (`Total Cash In`, `Total Cash Out`, `Balance`) di bagian paling bawah.
- **Form Cash In & Cash Out (Switch Tab)**: Input Tanggal, Total Uang (auto-separator ribuan), Kategori (dengan tombol tambah kategori manual), Notes, serta tombol **Save & Continue** dan **Save & Exit**.
- **Kategori Manual Tersimpan di DB**: Tambah, edit, dan hapus kategori Cash In / Cash Out. Saat kategori yang pernah dipakai dihapus, transaksi terkait otomatis dialihkan ke kategori fallback `"Lainnya"` tanpa menghapus transaksi.
- **Grafik (Charts)**: Analitik per akun terpilih dalam mode **Keseluruhan (All Time)**, **Mingguan (Weekly)**, dan **Bulanan (Monthly)** (Donut Chart kategori + Bar Chart perbandingan Cash In vs Cash Out).
- **Ekspor PDF ke Folder Manual**: Ekspor laporan PDF multi-halaman dan simpan langsung ke folder pilihan pengguna melalui Android Storage Access Framework (SAF), plus opsi pratinjau/cetak.
- **Aksesibilitas & Tampilan**: Dwibahasa (**Bahasa Indonesia** default, switch instan ke **English**), toggle **Light / Dark Mode**, dukungan TalkBack (`Semantics`), kontras warna WCAG AA, dan responsif terhadap skala font sistem.

## Dokumentasi
- Product Requirements Document: [docs/PRD.md](docs/PRD.md)

## Menjalankan Proyek
```bash
flutter pub get
dart run build_runner build --force-jit
flutter analyze
flutter test
flutter run
```
