import 'dart:ui' as ui;

/// A currency the user can price their mobile data in. [perGbMin]..[perGbMax]
/// is the slider range for "cost of 1 GB", sized for that currency.
class Currency {
  const Currency(
    this.code,
    this.symbol,
    this.name,
    this.perGbMin,
    this.perGbMax,
    this.perGbDefault,
    this.divisions,
  );
  final String code;
  final String symbol;
  final String name;
  final double perGbMin;
  final double perGbMax;
  final double perGbDefault;
  final int divisions;

  /// "$12", "Rs 120", "€4"; symbol-only so it fits small tiles.
  String fmt(num v) => '$symbol${v.round()}';
  String get label => '$symbol  ·  $name ($code)';
}

const kCurrencies = <Currency>[
  Currency('USD', r'$', 'US dollar', 1, 20, 5, 19),
  Currency('EUR', '€', 'Euro', 1, 20, 5, 19),
  Currency('GBP', '£', 'British pound', 1, 15, 4, 14),
  Currency('INR', '₹', 'Indian rupee', 5, 150, 20, 29),
  Currency('LKR', 'Rs ', 'Sri Lankan rupee', 20, 600, 100, 29),
  Currency('PKR', 'Rs ', 'Pakistani rupee', 20, 600, 100, 29),
  Currency('BDT', '৳', 'Bangladeshi taka', 10, 300, 60, 29),
  Currency('NGN', '₦', 'Nigerian naira', 100, 3000, 500, 29),
  Currency('ZAR', 'R', 'South African rand', 5, 150, 40, 29),
  Currency('BRL', r'R$', 'Brazilian real', 1, 40, 10, 39),
  Currency('IDR', 'Rp ', 'Indonesian rupiah', 2000, 60000, 10000, 29),
  Currency('PHP', '₱', 'Philippine peso', 10, 300, 50, 29),
  Currency('AUD', r'A$', 'Australian dollar', 1, 25, 8, 24),
  Currency('CAD', r'C$', 'Canadian dollar', 1, 25, 8, 24),
];

Currency currencyByCode(String? code) => kCurrencies.firstWhere(
  (c) => c.code == code,
  orElse: () => kCurrencies.first,
);

/// Best guess from the phone's region; the user can change it in You.
Currency guessCurrency() {
  final cc = ui.PlatformDispatcher.instance.locale.countryCode?.toUpperCase();
  const eu = {
    'DE', 'FR', 'ES', 'IT', 'NL', 'BE', 'AT', 'PT', 'IE', 'FI', 'GR', //
    'SK', 'SI', 'LT', 'LV', 'EE', 'LU', 'MT', 'CY', 'HR',
  };
  if (cc != null && eu.contains(cc)) return currencyByCode('EUR');
  const map = {
    'GB': 'GBP', 'IN': 'INR', 'LK': 'LKR', 'PK': 'PKR', 'BD': 'BDT', //
    'NG': 'NGN', 'ZA': 'ZAR', 'BR': 'BRL', 'ID': 'IDR', 'PH': 'PHP',
    'AU': 'AUD', 'CA': 'CAD',
  };
  return currencyByCode(map[cc]);
}
