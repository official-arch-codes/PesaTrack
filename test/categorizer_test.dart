import 'package:flutter_test/flutter_test.dart';
import 'package:pesa_track/models/mpesa_transaction.dart';
import 'package:pesa_track/services/categorizer.dart';

// Only business names are used below. No real people, numbers or codes.
void main() {
  group('Categorizer merchants', () {
    void expectCategory(List<String> names, String category) {
      for (final name in names) {
        expect(
          Categorizer.categorize(TxType.buyGoods, name),
          category,
          reason: name,
        );
      }
    }

    test('more supermarkets are Groceries', () {
      expectCategory(
        [
          'CLEANSHELF WESTLANDS',
          'EASTMATT MERU',
          'UKWALA SUPERMARKET',
          'KHETIA SUPERMARKET',
        ],
        'Groceries',
      );
    });

    test('more restaurants and cafes are Food & Drink', () {
      expectCategory(
        [
          'ARTCAFFE MERU',
          'DORMANS COFFEE',
          'GALITOS MERU',
          'DOMINOS MERU',
          'SUBWAY MERU',
        ],
        'Food & Drink',
      );
    });

    test('more fuel stations are Transport', () {
      expectCategory(
        [
          'KENOL KOBIL MERU',
          'OILIBYA THIKA ROAD',
          'GALANA PETROL STATION',
          'OLA ENERGY MERU',
          'GULF ENERGY MERU',
        ],
        'Transport',
      );
    });

    test('matching ignores upper and lower case', () {
      expectCategory(['cleanshelf', 'CleanShelf'], 'Groceries');
    });

    test('unknown merchants stay Other', () {
      expectCategory(['SOME RANDOM SHOP'], 'Other');
    });

    test('received money is always Income', () {
      expect(Categorizer.categorize(TxType.received, 'CLEANSHELF'), 'Income');
    });
  });
}
