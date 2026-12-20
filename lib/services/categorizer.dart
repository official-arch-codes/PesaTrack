import '../models/mpesa_transaction.dart';

/// Guesses a spending category from the transaction type and counterparty.
///
/// Add keywords to [_keywords] to teach the app about more merchants.
class Categorizer {
  static const Map<String, List<String>> _keywords = {
    'Groceries': [
      'quickmart',
      'naivas',
      'carrefour',
      'chandarana',
      'tuskys',
      'cleanshelf',
      'eastmatt',
      'khetia',
      'ukwala',
      'supermarket',
    ],
    'Food & Drink': [
      'java',
      'kfc',
      'pizza',
      'restaurant',
      'cafe',
      'chicken',
      'artcaffe',
      'dormans',
      'galitos',
      'dominos',
      'subway',
    ],
    'Transport': [
      'uber',
      'bolt',
      'little',
      'matatu',
      'shell',
      'total',
      'rubis',
      'kenol',
      'kobil',
      'oilibya',
      'ola energy',
      'galana',
      'gulf energy',
    ],
    'Utilities': [
      'kplc',
      'kenya power',
      'nairobi water',
      'zuku',
      'dstv',
      'gotv',
    ],
    'Telecom': ['safaricom', 'airtel', 'faiba'],
    'Education': ['school', 'university', 'college', 'helb'],
    'Health': ['pharmacy', 'hospital', 'clinic', 'chemist'],
  };

  static String categorize(TxType type, String counterparty) {
    if (type == TxType.received) return 'Income';
    if (type == TxType.airtime) return 'Airtime';
    if (type == TxType.withdraw) return 'Cash';
    if (type == TxType.give) return 'Income';

    final name = counterparty.toLowerCase();
    for (final entry in _keywords.entries) {
      if (entry.value.any(name.contains)) return entry.key;
    }
    return 'Other';
  }
}
