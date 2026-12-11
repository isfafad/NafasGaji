/// Translates built-in seeded category names according to the active locale
/// (`id` or `en`), while leaving custom user-created category names untouched.
class CategoryLocalizer {
  CategoryLocalizer._();

  static const Map<String, String> _idNormalized = {
    'Usaha / Freelance': 'Usaha / Sampingan',
  };

  static const Map<String, String> _idToEn = {
    'Gaji': 'Salary',
    'Bonus': 'Bonus',
    'Usaha / Sampingan': 'Side Income',
    'Usaha / Freelance': 'Side Income',
    'Investasi': 'Investment',
    'Lainnya': 'Others',
    'Makan & Minum': 'Food & Drink',
    'Transportasi': 'Transport',
    'Tagihan & Utilitas': 'Bills & Utilities',
    'Belanja': 'Shopping',
    'Kesehatan': 'Health',
    'Hiburan': 'Entertainment',
  };

  static String displayName(String rawName, String localeCode) {
    if (localeCode == 'en') {
      return _idToEn[rawName] ?? rawName;
    }
    return _idNormalized[rawName] ?? rawName;
  }
}
