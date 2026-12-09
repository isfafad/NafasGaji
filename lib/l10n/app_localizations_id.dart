// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'NafasGaji';

  @override
  String get accounts => 'Akun';

  @override
  String get selectAccount => 'Pilih Akun';

  @override
  String get manageAccounts => 'Kelola Akun';

  @override
  String get addAccount => 'Tambah Akun';

  @override
  String get editAccount => 'Ubah Akun';

  @override
  String get deleteAccount => 'Hapus Akun';

  @override
  String get accountName => 'Nama Akun';

  @override
  String get accountNameHint => 'Contoh: Gaji Bulanan, Dompet, BCA';

  @override
  String get accountNameRequired => 'Nama akun wajib diisi';

  @override
  String get accountNameDuplicate => 'Nama akun sudah digunakan';

  @override
  String get initialBalanceOptional => 'Saldo Awal (Opsional)';

  @override
  String get initialBalanceHelper =>
      'Jika diisi, otomatis dicatat sebagai Cash In awal';

  @override
  String get initialBalanceNote => 'Saldo Awal';

  @override
  String get noAccountsTitle => 'Belum Ada Akun Keuangan';

  @override
  String get noAccountsSubtitle =>
      'Buat akun uang pertama Anda (misal: Gaji Bulanan atau Kas Harian) untuk mulai mencatat arus kas.';

  @override
  String get createFirstAccount => 'Buat Akun Pertama';

  @override
  String deleteAccountConfirm(String name) {
    return 'Hapus akun \"$name\"? Seluruh transaksi pada akun ini akan ikut terhapus secara permanen.';
  }

  @override
  String get cashIn => 'Cash In';

  @override
  String get cashOut => 'Cash Out';

  @override
  String get date => 'Tanggal';

  @override
  String get amount => 'Total Uang';

  @override
  String get amountHint => 'Contoh: 2.474.722';

  @override
  String get amountRequired => 'Nominal wajib diisi';

  @override
  String get amountMustBePositive => 'Nominal harus lebih dari 0';

  @override
  String get category => 'Kategori';

  @override
  String get selectCategory => 'Pilih Kategori';

  @override
  String get categoryRequired => 'Kategori wajib dipilih';

  @override
  String get addCategory => 'Tambah Kategori';

  @override
  String get editCategory => 'Ubah Kategori';

  @override
  String get deleteCategory => 'Hapus Kategori';

  @override
  String get manageCategories => 'Kelola Kategori';

  @override
  String get categoryName => 'Nama Kategori';

  @override
  String get categoryNameHint => 'Contoh: Kopi, Bonus Proyek';

  @override
  String get categoryNameRequired => 'Nama kategori wajib diisi';

  @override
  String get categoryNameDuplicate => 'Kategori sudah ada';

  @override
  String deleteCategoryConfirm(String name) {
    return 'Hapus kategori \"$name\"? Transaksi lama yang memakai kategori ini akan otomatis dipindahkan ke \"Lainnya\".';
  }

  @override
  String get systemFallbackCategory => 'Kategori bawaan (tidak dapat dihapus)';

  @override
  String get notes => 'Catatan';

  @override
  String get notesHint => 'Tambahkan keterangan transaksi (opsional)';

  @override
  String get saveAndContinue => 'Simpan & Lanjut';

  @override
  String get saveAndExit => 'Simpan & Keluar';

  @override
  String get saveChanges => 'Simpan Perubahan';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Hapus';

  @override
  String get close => 'Tutup';

  @override
  String get addTransaction => 'Tambah Transaksi';

  @override
  String get editTransaction => 'Edit Transaksi';

  @override
  String get transactionDetail => 'Detail Transaksi';

  @override
  String get transactionSaved => 'Transaksi berhasil disimpan';

  @override
  String get transactionUpdated => 'Transaksi berhasil diperbarui';

  @override
  String get transactionDeleted => 'Transaksi berhasil dihapus';

  @override
  String get deleteTransactionConfirm => 'Hapus transaksi ini secara permanen?';

  @override
  String get totalCashIn => 'Total Cash In';

  @override
  String get totalCashOut => 'Total Cash Out';

  @override
  String get balance => 'Saldo';

  @override
  String get noTransactionsTitle => 'Belum Ada Transaksi';

  @override
  String get noTransactionsSubtitle =>
      'Tekan tombol Cash In atau Cash Out di atas untuk mulai mencatat.';

  @override
  String get charts => 'Grafik';

  @override
  String get allTime => 'Keseluruhan';

  @override
  String get weekly => 'Mingguan';

  @override
  String get monthly => 'Bulanan';

  @override
  String get byCategory => 'Per Kategori';

  @override
  String get cashInVsCashOut => 'Perbandingan Cash In vs Cash Out';

  @override
  String get noChartData => 'Belum ada transaksi pada periode ini.';

  @override
  String get exportPdf => 'Ekspor PDF';

  @override
  String get exportPdfTitle => 'Ekspor Laporan PDF';

  @override
  String get exportScope => 'Pilih Periode Laporan';

  @override
  String get customRange => 'Rentang Tanggal';

  @override
  String get startDate => 'Tanggal Mulai';

  @override
  String get endDate => 'Tanggal Selesai';

  @override
  String get selectMonth => 'Pilih Bulan';

  @override
  String get savePdfToFolder => 'Simpan PDF ke Folder';

  @override
  String get previewAndPrint => 'Pratinjau / Cetak';

  @override
  String pdfSavedSuccess(String path) {
    return 'PDF berhasil disimpan ke: $path';
  }

  @override
  String get pdfSaveCancelled => 'Penyimpanan PDF dibatalkan';

  @override
  String pdfExportError(String error) {
    return 'Gagal mengekspor PDF: $error';
  }

  @override
  String get pdfReportTitle => 'Laporan Keuangan - NafasGaji';

  @override
  String get pdfPrintedAt => 'Dicetak pada';

  @override
  String get pdfPeriod => 'Periode';

  @override
  String get pdfNo => 'No';

  @override
  String get settings => 'Pengaturan';

  @override
  String get language => 'Bahasa';

  @override
  String get indonesian => 'Bahasa Indonesia';

  @override
  String get english => 'English';

  @override
  String get appearance => 'Tampilan';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get lightMode => 'Mode Terang';

  @override
  String get themeToggleSubtitle => 'Ganti antara tema terang dan gelap';

  @override
  String get accessibilityNote =>
      'Aplikasi mendukung TalkBack, kontras warna tinggi, dan skala teks sistem.';

  @override
  String semanticsCashInRow(String date, String category, String amount) {
    return 'Pemasukan tanggal $date, kategori $category, sebesar $amount';
  }

  @override
  String semanticsCashOutRow(String date, String category, String amount) {
    return 'Pengeluaran tanggal $date, kategori $category, sebesar $amount';
  }

  @override
  String semanticsAccountSelector(String name) {
    return 'Akun aktif $name. Ketuk untuk mengganti atau mengelola akun.';
  }

  @override
  String get semanticsPreviousPeriod => 'Periode sebelumnya';

  @override
  String get semanticsNextPeriod => 'Periode berikutnya';

  @override
  String periodWeekLabel(String start, String end) {
    return 'Minggu $start - $end';
  }

  @override
  String get invalidDateRange =>
      'Tanggal mulai tidak boleh melebihi tanggal selesai';

  @override
  String get colorTag => 'Warna Penanda';

  @override
  String weekShort(int number) {
    return 'M$number';
  }

  @override
  String get accountCreated => 'Akun berhasil dibuat';

  @override
  String get accountUpdated => 'Akun berhasil diperbarui';

  @override
  String get accountDeleted => 'Akun berhasil dihapus';

  @override
  String get categoryCreated => 'Kategori berhasil ditambahkan';

  @override
  String get categoryUpdated => 'Kategori berhasil diperbarui';

  @override
  String get categoryDeleted => 'Kategori berhasil dihapus';

  @override
  String get noNotes => 'Tanpa catatan';

  @override
  String get type => 'Tipe';

  @override
  String transactionsCount(int count) {
    return '$count transaksi';
  }
}
