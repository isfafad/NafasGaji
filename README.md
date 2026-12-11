# NafasGaji

Aplikasi manajemen keuangan pribadi offline-first berbasis **Flutter (Android)** menggunakan arsitektur **MVVM + Riverpod** dan database lokal **Drift (SQLite)** yang dirancang siap ekspansi ke server **MySQL / PostgreSQL**.

## Fitur Utama
- **Navigasi Bawah (Bottom Navigation)**: Akses cepat ke **Beranda**, **Grafik**, **Kategori**, dan **Pengaturan**.
- **Multi-Akun (Buku Kas / Dompet)**: Tanpa autentikasi; dukung buat, pilih, ubah, hapus akun, serta **Saldo Awal opsional** yang otomatis dicatat sebagai **Uang Masuk**.
- **Beranda & Tabel Buku Kas**: Tombol **Uang Masuk** & **Uang Keluar**, tabel `Tanggal | Uang Masuk | Uang Keluar` (format Rupiah bulat seperti `Rp.2.474.722`), aksi **Ubah & Hapus** pada setiap transaksi, serta panel ringkasan bawah (`Total Uang Masuk`, `Total Uang Keluar`, `Saldo`).
- **Form Transaksi Ringkas (Switch Tab)**: Switch tab **Uang Masuk / Uang Keluar**, input Tanggal, Total Uang (pemisah ribuan otomatis), Kategori (+ tambah kategori manual), Catatan, serta tombol **Simpan & Lanjut** dan **Simpan & Keluar**.
- **Kategori Manual Tersimpan di DB**: Tambah, ubah, dan hapus kategori. Saat kategori yang pernah dipakai dihapus, transaksi terkait otomatis dialihkan ke kategori `"Lainnya"` tanpa menghapus transaksi.
- **Grafik Keuangan**: Analitik per akun aktif dalam mode **Keseluruhan**, **Mingguan**, dan **Bulanan** (Donut Chart per kategori + Bar Chart perbandingan Uang Masuk vs Uang Keluar).
- **Ekspor PDF ke Folder Manual**: Ekspor laporan PDF multi-halaman dan simpan langsung ke folder pilihan pengguna melalui Android Storage Access Framework (SAF), disertai opsi Pratinjau/Cetak.
- **Dwibahasa & Tema**: Default **Bahasa Indonesia** penuh (bisa ganti ke **Bahasa Inggris**) serta toggle **Mode Terang / Mode Gelap**.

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
