import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// Nama aplikasi
  ///
  /// In id, this message translates to:
  /// **'NafasGaji'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navCharts.
  ///
  /// In id, this message translates to:
  /// **'Grafik'**
  String get navCharts;

  /// No description provided for @navCategories.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get navCategories;

  /// No description provided for @navSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navSettings;

  /// No description provided for @accounts.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get accounts;

  /// No description provided for @activeAccountLabel.
  ///
  /// In id, this message translates to:
  /// **'Akun Aktif'**
  String get activeAccountLabel;

  /// No description provided for @selectAccount.
  ///
  /// In id, this message translates to:
  /// **'Pilih Akun'**
  String get selectAccount;

  /// No description provided for @manageAccounts.
  ///
  /// In id, this message translates to:
  /// **'Kelola Akun Keuangan'**
  String get manageAccounts;

  /// No description provided for @manageAccountsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Tambah, ganti, ubah nama, atau hapus akun uang'**
  String get manageAccountsSubtitle;

  /// No description provided for @addAccount.
  ///
  /// In id, this message translates to:
  /// **'Tambah Akun'**
  String get addAccount;

  /// No description provided for @editAccount.
  ///
  /// In id, this message translates to:
  /// **'Ubah Akun'**
  String get editAccount;

  /// No description provided for @deleteAccount.
  ///
  /// In id, this message translates to:
  /// **'Hapus Akun'**
  String get deleteAccount;

  /// No description provided for @accountName.
  ///
  /// In id, this message translates to:
  /// **'Nama Akun'**
  String get accountName;

  /// No description provided for @accountNameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Gaji Bulanan, Dompet, BCA'**
  String get accountNameHint;

  /// No description provided for @accountNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama akun wajib diisi'**
  String get accountNameRequired;

  /// No description provided for @accountNameDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Nama akun sudah digunakan'**
  String get accountNameDuplicate;

  /// No description provided for @initialBalanceOptional.
  ///
  /// In id, this message translates to:
  /// **'Saldo Awal (Opsional)'**
  String get initialBalanceOptional;

  /// No description provided for @initialBalanceHelper.
  ///
  /// In id, this message translates to:
  /// **'Otomatis dicatat sebagai Uang Masuk awal jika diisi'**
  String get initialBalanceHelper;

  /// No description provided for @initialBalanceNote.
  ///
  /// In id, this message translates to:
  /// **'Saldo Awal'**
  String get initialBalanceNote;

  /// No description provided for @noAccountsTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum Ada Akun Keuangan'**
  String get noAccountsTitle;

  /// No description provided for @noAccountsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Buat akun uang pertama Anda (misal: Gaji Bulanan atau Kas Harian) untuk mulai mencatat arus kas.'**
  String get noAccountsSubtitle;

  /// No description provided for @createFirstAccount.
  ///
  /// In id, this message translates to:
  /// **'Buat Akun Pertama'**
  String get createFirstAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun \"{name}\"? Seluruh transaksi pada akun ini akan ikut terhapus secara permanen.'**
  String deleteAccountConfirm(String name);

  /// No description provided for @cashIn.
  ///
  /// In id, this message translates to:
  /// **'Uang Masuk'**
  String get cashIn;

  /// No description provided for @cashOut.
  ///
  /// In id, this message translates to:
  /// **'Uang Keluar'**
  String get cashOut;

  /// No description provided for @date.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get date;

  /// No description provided for @today.
  ///
  /// In id, this message translates to:
  /// **'Hari Ini'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get yesterday;

  /// No description provided for @selectDate.
  ///
  /// In id, this message translates to:
  /// **'Pilih Tanggal'**
  String get selectDate;

  /// No description provided for @amount.
  ///
  /// In id, this message translates to:
  /// **'Total Uang'**
  String get amount;

  /// No description provided for @amountHint.
  ///
  /// In id, this message translates to:
  /// **'2.474.722'**
  String get amountHint;

  /// No description provided for @amountRequired.
  ///
  /// In id, this message translates to:
  /// **'Nominal wajib diisi'**
  String get amountRequired;

  /// No description provided for @amountMustBePositive.
  ///
  /// In id, this message translates to:
  /// **'Nominal harus lebih dari 0'**
  String get amountMustBePositive;

  /// No description provided for @category.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get category;

  /// No description provided for @selectCategory.
  ///
  /// In id, this message translates to:
  /// **'Pilih Kategori'**
  String get selectCategory;

  /// No description provided for @categoryRequired.
  ///
  /// In id, this message translates to:
  /// **'Kategori wajib dipilih'**
  String get categoryRequired;

  /// No description provided for @addCategory.
  ///
  /// In id, this message translates to:
  /// **'Tambah Kategori'**
  String get addCategory;

  /// No description provided for @addCategoryShort.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get addCategoryShort;

  /// No description provided for @editCategory.
  ///
  /// In id, this message translates to:
  /// **'Ubah Kategori'**
  String get editCategory;

  /// No description provided for @deleteCategory.
  ///
  /// In id, this message translates to:
  /// **'Hapus Kategori'**
  String get deleteCategory;

  /// No description provided for @manageCategories.
  ///
  /// In id, this message translates to:
  /// **'Kelola Kategori'**
  String get manageCategories;

  /// No description provided for @categoryName.
  ///
  /// In id, this message translates to:
  /// **'Nama Kategori'**
  String get categoryName;

  /// No description provided for @categoryNameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Kopi, Bonus Proyek'**
  String get categoryNameHint;

  /// No description provided for @categoryNameRequired.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori wajib diisi'**
  String get categoryNameRequired;

  /// No description provided for @categoryNameDuplicate.
  ///
  /// In id, this message translates to:
  /// **'Kategori sudah ada'**
  String get categoryNameDuplicate;

  /// No description provided for @deleteCategoryConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus kategori \"{name}\"? Transaksi lama yang memakai kategori ini akan otomatis dipindahkan ke \"Lainnya\".'**
  String deleteCategoryConfirm(String name);

  /// No description provided for @systemFallbackCategory.
  ///
  /// In id, this message translates to:
  /// **'Kategori bawaan (tidak dapat dihapus)'**
  String get systemFallbackCategory;

  /// No description provided for @notes.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get notes;

  /// No description provided for @notesOptional.
  ///
  /// In id, this message translates to:
  /// **'Catatan (Opsional)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In id, this message translates to:
  /// **'Tulis keterangan singkat...'**
  String get notesHint;

  /// No description provided for @saveAndContinue.
  ///
  /// In id, this message translates to:
  /// **'Simpan & Lanjut'**
  String get saveAndContinue;

  /// No description provided for @saveAndExit.
  ///
  /// In id, this message translates to:
  /// **'Simpan & Keluar'**
  String get saveAndExit;

  /// No description provided for @saveChanges.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get saveChanges;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close;

  /// No description provided for @addTransaction.
  ///
  /// In id, this message translates to:
  /// **'Tambah Transaksi'**
  String get addTransaction;

  /// No description provided for @editTransaction.
  ///
  /// In id, this message translates to:
  /// **'Ubah Transaksi'**
  String get editTransaction;

  /// No description provided for @transactionDetail.
  ///
  /// In id, this message translates to:
  /// **'Rincian Transaksi'**
  String get transactionDetail;

  /// No description provided for @transactionSaved.
  ///
  /// In id, this message translates to:
  /// **'Transaksi berhasil disimpan'**
  String get transactionSaved;

  /// No description provided for @transactionUpdated.
  ///
  /// In id, this message translates to:
  /// **'Transaksi berhasil diperbarui'**
  String get transactionUpdated;

  /// No description provided for @transactionDeleted.
  ///
  /// In id, this message translates to:
  /// **'Transaksi berhasil dihapus'**
  String get transactionDeleted;

  /// No description provided for @deleteTransactionConfirm.
  ///
  /// In id, this message translates to:
  /// **'Hapus transaksi ini secara permanen?'**
  String get deleteTransactionConfirm;

  /// No description provided for @totalCashIn.
  ///
  /// In id, this message translates to:
  /// **'Total Uang Masuk'**
  String get totalCashIn;

  /// No description provided for @totalCashOut.
  ///
  /// In id, this message translates to:
  /// **'Total Uang Keluar'**
  String get totalCashOut;

  /// No description provided for @balance.
  ///
  /// In id, this message translates to:
  /// **'Saldo'**
  String get balance;

  /// No description provided for @noTransactionsTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum Ada Transaksi'**
  String get noTransactionsTitle;

  /// No description provided for @noTransactionsSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ketuk tombol Uang Masuk atau Uang Keluar di bawah untuk mulai mencatat.'**
  String get noTransactionsSubtitle;

  /// No description provided for @charts.
  ///
  /// In id, this message translates to:
  /// **'Grafik Keuangan'**
  String get charts;

  /// No description provided for @allTime.
  ///
  /// In id, this message translates to:
  /// **'Keseluruhan'**
  String get allTime;

  /// No description provided for @weekly.
  ///
  /// In id, this message translates to:
  /// **'Mingguan'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In id, this message translates to:
  /// **'Bulanan'**
  String get monthly;

  /// No description provided for @byCategory.
  ///
  /// In id, this message translates to:
  /// **'Rincian per Kategori'**
  String get byCategory;

  /// No description provided for @cashInVsCashOut.
  ///
  /// In id, this message translates to:
  /// **'Uang Masuk vs Uang Keluar'**
  String get cashInVsCashOut;

  /// No description provided for @noChartData.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi pada periode ini.'**
  String get noChartData;

  /// No description provided for @exportPdf.
  ///
  /// In id, this message translates to:
  /// **'Ekspor PDF'**
  String get exportPdf;

  /// No description provided for @exportPdfTitle.
  ///
  /// In id, this message translates to:
  /// **'Ekspor Laporan PDF'**
  String get exportPdfTitle;

  /// No description provided for @exportScope.
  ///
  /// In id, this message translates to:
  /// **'Periode Laporan'**
  String get exportScope;

  /// No description provided for @customRange.
  ///
  /// In id, this message translates to:
  /// **'Rentang Tanggal'**
  String get customRange;

  /// No description provided for @startDate.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In id, this message translates to:
  /// **'Selesai'**
  String get endDate;

  /// No description provided for @selectMonth.
  ///
  /// In id, this message translates to:
  /// **'Pilih Bulan'**
  String get selectMonth;

  /// No description provided for @savePdfToFolder.
  ///
  /// In id, this message translates to:
  /// **'Simpan ke Folder'**
  String get savePdfToFolder;

  /// No description provided for @previewAndPrint.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau / Cetak'**
  String get previewAndPrint;

  /// No description provided for @pdfSavedSuccess.
  ///
  /// In id, this message translates to:
  /// **'PDF berhasil disimpan ke: {path}'**
  String pdfSavedSuccess(String path);

  /// No description provided for @pdfSaveCancelled.
  ///
  /// In id, this message translates to:
  /// **'Penyimpanan PDF dibatalkan'**
  String get pdfSaveCancelled;

  /// No description provided for @pdfExportError.
  ///
  /// In id, this message translates to:
  /// **'Gagal mengekspor PDF: {error}'**
  String pdfExportError(String error);

  /// No description provided for @pdfReportTitle.
  ///
  /// In id, this message translates to:
  /// **'Laporan Keuangan - NafasGaji'**
  String get pdfReportTitle;

  /// No description provided for @pdfPrintedAt.
  ///
  /// In id, this message translates to:
  /// **'Dicetak pada'**
  String get pdfPrintedAt;

  /// No description provided for @pdfPeriod.
  ///
  /// In id, this message translates to:
  /// **'Periode'**
  String get pdfPeriod;

  /// No description provided for @pdfNo.
  ///
  /// In id, this message translates to:
  /// **'No'**
  String get pdfNo;

  /// No description provided for @settings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Aplikasi'**
  String get language;

  /// No description provided for @indonesian.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get indonesian;

  /// No description provided for @english.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Inggris'**
  String get english;

  /// No description provided for @appearance.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Gelap'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Terang'**
  String get lightMode;

  /// No description provided for @themeToggleSubtitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti tampilan antara terang dan gelap'**
  String get themeToggleSubtitle;

  /// No description provided for @periodWeekLabel.
  ///
  /// In id, this message translates to:
  /// **'{start} - {end}'**
  String periodWeekLabel(String start, String end);

  /// No description provided for @invalidDateRange.
  ///
  /// In id, this message translates to:
  /// **'Tanggal mulai tidak boleh melebihi tanggal selesai'**
  String get invalidDateRange;

  /// No description provided for @colorTag.
  ///
  /// In id, this message translates to:
  /// **'Warna Kategori'**
  String get colorTag;

  /// No description provided for @weekShort.
  ///
  /// In id, this message translates to:
  /// **'M{number}'**
  String weekShort(int number);

  /// No description provided for @accountCreated.
  ///
  /// In id, this message translates to:
  /// **'Akun berhasil dibuat'**
  String get accountCreated;

  /// No description provided for @accountUpdated.
  ///
  /// In id, this message translates to:
  /// **'Akun berhasil diperbarui'**
  String get accountUpdated;

  /// No description provided for @accountDeleted.
  ///
  /// In id, this message translates to:
  /// **'Akun berhasil dihapus'**
  String get accountDeleted;

  /// No description provided for @categoryCreated.
  ///
  /// In id, this message translates to:
  /// **'Kategori berhasil ditambahkan'**
  String get categoryCreated;

  /// No description provided for @categoryUpdated.
  ///
  /// In id, this message translates to:
  /// **'Kategori berhasil diperbarui'**
  String get categoryUpdated;

  /// No description provided for @categoryDeleted.
  ///
  /// In id, this message translates to:
  /// **'Kategori berhasil dihapus'**
  String get categoryDeleted;

  /// No description provided for @noNotes.
  ///
  /// In id, this message translates to:
  /// **'Tanpa catatan'**
  String get noNotes;

  /// No description provided for @type.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get type;

  /// No description provided for @transactionsCount.
  ///
  /// In id, this message translates to:
  /// **'{count} transaksi'**
  String transactionsCount(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
