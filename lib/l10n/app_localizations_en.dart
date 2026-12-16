// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'NafasGaji';

  @override
  String get navHome => 'Home';

  @override
  String get navCharts => 'Charts';

  @override
  String get navCategories => 'Categories';

  @override
  String get navSettings => 'Settings';

  @override
  String get accounts => 'Accounts';

  @override
  String get activeAccountLabel => 'Active Account';

  @override
  String get selectAccount => 'Select Account';

  @override
  String get manageAccounts => 'Manage Financial Accounts';

  @override
  String get manageAccountsSubtitle =>
      'Add, switch, rename, or delete money accounts';

  @override
  String get addAccount => 'Add Account';

  @override
  String get editAccount => 'Edit Account';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get accountName => 'Account Name';

  @override
  String get accountNameHint => 'e.g., Monthly Salary, Wallet, Bank';

  @override
  String get accountNameRequired => 'Account name is required';

  @override
  String get accountNameDuplicate => 'Account name already exists';

  @override
  String get initialBalanceOptional => 'Initial Balance (Optional)';

  @override
  String get initialBalanceHelper =>
      'Automatically recorded as opening Cash In if entered';

  @override
  String get initialBalanceNote => 'Initial Balance';

  @override
  String get noAccountsTitle => 'No Financial Accounts Yet';

  @override
  String get noAccountsSubtitle =>
      'Create your first money account (e.g., Monthly Salary or Daily Cash) to start tracking cash flow.';

  @override
  String get createFirstAccount => 'Create First Account';

  @override
  String deleteAccountConfirm(String name) {
    return 'Delete account \"$name\"? All transactions in this account will be permanently deleted.';
  }

  @override
  String get cashIn => 'Cash In';

  @override
  String get cashOut => 'Cash Out';

  @override
  String get date => 'Date';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get selectDate => 'Select Date';

  @override
  String get amount => 'Amount';

  @override
  String get amountHint => '2.474.722';

  @override
  String get amountRequired => 'Amount is required';

  @override
  String get amountMustBePositive => 'Amount must be greater than 0';

  @override
  String get category => 'Category';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get categoryRequired => 'Category is required';

  @override
  String get addCategory => 'Add Category';

  @override
  String get addCategoryShort => 'Add';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get deleteCategory => 'Delete Category';

  @override
  String get manageCategories => 'Manage Categories';

  @override
  String get categoryName => 'Category Name';

  @override
  String get categoryNameHint => 'e.g., Coffee, Project Bonus';

  @override
  String get categoryNameRequired => 'Category name is required';

  @override
  String get categoryNameDuplicate => 'Category already exists';

  @override
  String deleteCategoryConfirm(String name) {
    return 'Delete category \"$name\"? Existing transactions using this category will automatically move to \"Others\".';
  }

  @override
  String get systemFallbackCategory => 'Default category (cannot be deleted)';

  @override
  String get notes => 'Notes';

  @override
  String get notesOptional => 'Notes (Optional)';

  @override
  String get notesHint => 'Write a short note...';

  @override
  String get saveAndContinue => 'Save & Continue';

  @override
  String get saveAndExit => 'Save & Exit';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get addTransaction => 'Add Transaction';

  @override
  String get editTransaction => 'Edit Transaction';

  @override
  String get transactionDetail => 'Transaction Details';

  @override
  String get transactionSaved => 'Transaction saved';

  @override
  String get transactionUpdated => 'Transaction updated';

  @override
  String get transactionDeleted => 'Transaction deleted';

  @override
  String get deleteTransactionConfirm => 'Permanently delete this transaction?';

  @override
  String get totalCashIn => 'Total Cash In';

  @override
  String get totalCashOut => 'Total Cash Out';

  @override
  String get balance => 'Balance';

  @override
  String get noTransactionsTitle => 'No Transactions Yet';

  @override
  String get noTransactionsSubtitle =>
      'Tap Cash In or Cash Out below to start recording.';

  @override
  String get charts => 'Financial Charts';

  @override
  String get allTime => 'All Time';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get byCategory => 'Category Breakdown';

  @override
  String get cashInVsCashOut => 'Cash In vs Cash Out';

  @override
  String get noChartData => 'No transactions in this period.';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportPdfTitle => 'Export PDF Report';

  @override
  String get exportScope => 'Report Period';

  @override
  String get customRange => 'Date Range';

  @override
  String get startDate => 'Start';

  @override
  String get endDate => 'End';

  @override
  String get selectMonth => 'Select Month';

  @override
  String get savePdfToFolder => 'Save to Folder';

  @override
  String get previewAndPrint => 'Preview / Print';

  @override
  String pdfSavedSuccess(String path) {
    return 'PDF saved to: $path';
  }

  @override
  String get pdfSaveCancelled => 'PDF save cancelled';

  @override
  String pdfExportError(String error) {
    return 'Failed to export PDF: $error';
  }

  @override
  String get pdfReportTitle => 'Financial Report - NafasGaji';

  @override
  String get pdfPrintedAt => 'Printed at';

  @override
  String get pdfPeriod => 'Period';

  @override
  String get pdfNo => 'No';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'App Language';

  @override
  String get indonesian => 'Indonesian';

  @override
  String get english => 'English';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get themeToggleSubtitle => 'Switch between light and dark theme';

  @override
  String periodWeekLabel(String start, String end) {
    return '$start - $end';
  }

  @override
  String get invalidDateRange => 'Start date cannot be after end date';

  @override
  String get colorTag => 'Category Color';

  @override
  String weekShort(int number) {
    return 'W$number';
  }

  @override
  String get accountCreated => 'Account created';

  @override
  String get accountUpdated => 'Account updated';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get categoryCreated => 'Category added';

  @override
  String get categoryUpdated => 'Category updated';

  @override
  String get categoryDeleted => 'Category deleted';

  @override
  String get noNotes => 'No notes';

  @override
  String get type => 'Type';

  @override
  String transactionsCount(int count) {
    return '$count transactions';
  }
}
