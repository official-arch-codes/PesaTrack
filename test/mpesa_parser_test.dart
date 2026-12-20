import 'package:flutter_test/flutter_test.dart';
import 'package:pesa_track/models/mpesa_transaction.dart';
import 'package:pesa_track/services/mpesa_parser.dart';

// All names, numbers and codes below are made up.
const sent =
    'SGH7K2L9QP Confirmed. Ksh500.00 sent to JOHN MWANGI 0712345678 on 17/7/24 at 2:15 PM. New M-PESA balance is Ksh1,234.56. Transaction cost, Ksh7.00.';
const received =
    'SGH8M3N0RT Confirmed.You have received Ksh1,000.00 from JANE WANJIKU 0722345678 on 18/7/24 at 9:05 AM. New M-PESA balance is Ksh2,234.56.';
const buyGoods =
    'SGI1A2B3C4 Confirmed. Ksh350.00 paid to QUICKMART SUPERMARKET. on 19/7/24 at 6:30 PM.New M-PESA balance is Ksh1,884.56. Transaction cost, Ksh0.00.';
const paybill =
    'SGI5D6E7F8 Confirmed. Ksh1,200.00 sent to KPLC PREPAID for account 1234567 on 20/7/24 at 8:00 PM New M-PESA balance is Ksh684.56. Transaction cost, Ksh0.00.';
const withdraw =
    'SGJ9G0H1J2 Confirmed. on 21/7/24 at 10:20 AM Withdraw Ksh2,000.00 from 123456 - MAMA MBOGA AGENT New M-PESA balance is Ksh500.00. Transaction cost, Ksh29.00.';
const airtime =
    'SGK2L3M4N5 Confirmed. You bought Ksh50.00 of airtime on 22/7/24 at 7:45 AM. New M-PESA balance is Ksh450.00.';
const give =
    'SGH3D4E5F6 Confirmed. You gave Ksh1,000.00 to JANE AGENT 0712345678 on 23/7/24 at 4:30 PM. New M-PESA balance is Ksh1,450.00.';

void main() {
  group('MpesaParser', () {
    test('parses money sent to a person', () {
      final tx = MpesaParser.parse(sent)!;
      expect(tx.code, 'SGH7K2L9QP');
      expect(tx.type, TxType.sent);
      expect(tx.amount, 500.0);
      expect(tx.counterparty, 'JOHN MWANGI');
      expect(tx.date, DateTime(2024, 7, 17, 14, 15));
      expect(tx.balance, 1234.56);
    });

    test('parses money received', () {
      final tx = MpesaParser.parse(received)!;
      expect(tx.type, TxType.received);
      expect(tx.amount, 1000.0);
      expect(tx.counterparty, 'JANE WANJIKU');
      expect(tx.category, 'Income');
      expect(tx.date, DateTime(2024, 7, 18, 9, 5));
    });

    test('parses a till payment and categorises it', () {
      final tx = MpesaParser.parse(buyGoods)!;
      expect(tx.type, TxType.buyGoods);
      expect(tx.counterparty, 'QUICKMART SUPERMARKET');
      expect(tx.category, 'Groceries');
    });

    test('parses a paybill payment', () {
      final tx = MpesaParser.parse(paybill)!;
      expect(tx.type, TxType.paybill);
      expect(tx.amount, 1200.0);
      expect(tx.counterparty, 'KPLC PREPAID');
      expect(tx.category, 'Utilities');
    });

    test('parses an agent withdrawal', () {
      final tx = MpesaParser.parse(withdraw)!;
      expect(tx.type, TxType.withdraw);
      expect(tx.amount, 2000.0);
      expect(tx.counterparty, '123456 - MAMA MBOGA AGENT');
      expect(tx.category, 'Cash');
      expect(tx.date, DateTime(2024, 7, 21, 10, 20));
    });

    test('parses an airtime purchase', () {
      final tx = MpesaParser.parse(airtime)!;
      expect(tx.type, TxType.airtime);
      expect(tx.amount, 50.0);
      expect(tx.category, 'Airtime');
    });

    test('parses a cash give deposit', () {
      final tx = MpesaParser.parse(give)!;
      expect(tx.type, TxType.give);
      expect(tx.amount, 1000.0);
      expect(tx.counterparty, 'JANE AGENT');
      expect(tx.category, 'Income');
      expect(tx.date, DateTime(2024, 7, 23, 16, 30));
    });

    test('returns null for text that is not an M-Pesa message', () {
      expect(MpesaParser.parse('Hello, how are you?'), isNull);
    });

    test('parseAll splits several pasted messages', () {
      final all = MpesaParser.parseAll('$sent\n\n$received\n$airtime');
      expect(
        all.map((t) => t.code),
        ['SGH7K2L9QP', 'SGH8M3N0RT', 'SGK2L3M4N5'],
      );
    });
  });
}
