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
  String get navHome => 'Beranda';

  @override
  String get navCharts => 'Grafik';

  @override
  String get navCategories => 'Kategori';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get accounts => 'Akun';

  @override
  String get activeAccountLabel => 'Akun Aktif';

  @override
  String get selectAccount => 'Pilih Akun';

  @override
  String get manageAccounts => 'Kelola Akun Keuangan';

  @override
  String get manageAccountsSubtitle =>
      'Tambah, ganti, ubah nama, atau hapus akun uang';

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
      'Otomatis dicatat sebagai Uang Masuk awal jika diisi';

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
  String get cashIn => 'Uang Masuk';

  @override
  String get cashOut => 'Uang Keluar';

  @override
  String get date => 'Tanggal';

  @override
  String get today => 'Hari Ini';

  @override
  String get yesterday => 'Kemarin';

  @override
  String get selectDate => 'Pilih Tanggal';

  @override
  String get amount => 'Total Uang';

  @override
  String get amountHint => '2.474.722';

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
  String get addCategoryShort => 'Tambah';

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
  String get notesOptional => 'Catatan (Opsional)';

  @override
  String get notesHint => 'Tulis keterangan singkat...';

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
  String get edit => 'Ubah';

  @override
  String get delete => 'Hapus';

  @override
  String get close => 'Tutup';

  @override
  String get addTransaction => 'Tambah Transaksi';

  @override
  String get editTransaction => 'Ubah Transaksi';

  @override
  String get transactionDetail => 'Rincian Transaksi';

  @override
  String get transactionSaved => 'Transaksi berhasil disimpan';

  @override
  String get transactionUpdated => 'Transaksi berhasil diperbarui';

  @override
  String get transactionDeleted => 'Transaksi berhasil dihapus';

  @override
  String get deleteTransactionConfirm => 'Hapus transaksi ini secara permanen?';

  @override
  String get totalCashIn => 'Total Uang Masuk';

  @override
  String get totalCashOut => 'Total Uang Keluar';

  @override
  String get balance => 'Saldo';

  @override
  String get noTransactionsTitle => 'Belum Ada Transaksi';

  @override
  String get noTransactionsSubtitle =>
      'Ketuk tombol Uang Masuk atau Uang Keluar di bawah untuk mulai mencatat.';

  @override
  String get charts => 'Grafik Keuangan';

  @override
  String get allTime => 'Keseluruhan';

  @override
  String get weekly => 'Mingguan';

  @override
  String get monthly => 'Bulanan';

  @override
  String get byCategory => 'Rincian per Kategori';

  @override
  String get cashInVsCashOut => 'Uang Masuk vs Uang Keluar';

  @override
  String get noChartData => 'Belum ada transaksi pada periode ini.';

  @override
  String get exportPdf => 'Ekspor PDF';

  @override
  String get exportPdfTitle => 'Ekspor Laporan PDF';

  @override
  String get exportScope => 'Periode Laporan';

  @override
  String get customRange => 'Rentang Tanggal';

  @override
  String get startDate => 'Mulai';

  @override
  String get endDate => 'Selesai';

  @override
  String get selectMonth => 'Pilih Bulan';

  @override
  String get savePdfToFolder => 'Simpan ke Folder';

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
  String get language => 'Bahasa Aplikasi';

  @override
  String get indonesian => 'Bahasa Indonesia';

  @override
  String get english => 'Bahasa Inggris';

  @override
  String get appearance => 'Tampilan';

  @override
  String get darkMode => 'Mode Gelap';

  @override
  String get lightMode => 'Mode Terang';

  @override
  String get themeToggleSubtitle => 'Ganti tampilan antara terang dan gelap';

  @override
  String periodWeekLabel(String start, String end) {
    return '$start - $end';
  }

  @override
  String get invalidDateRange =>
      'Tanggal mulai tidak boleh melebihi tanggal selesai';

  @override
  String get colorTag => 'Warna Kategori';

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
  String get type => 'Jenis';

  @override
  String transactionsCount(int count) {
    return '$count transaksi';
  }
}
