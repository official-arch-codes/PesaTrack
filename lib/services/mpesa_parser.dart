import '../models/mpesa_transaction.dart';
import 'categorizer.dart';

/// Turns M-Pesa confirmation SMS text into [MpesaTransaction]s.
///
/// Message wording changes from time to time. If a message is not recognised,
/// add a sample to `test/mpesa_parser_test.dart` and adjust the patterns here.
class MpesaParser {
  static final RegExp _code = RegExp(r'\b([A-Z0-9]{10}) Confirmed');
  static final RegExp _amount =
      RegExp(r'Ksh\s?([\d,]+(?:\.\d+)?)', caseSensitive: false);
  static final RegExp _balance =
      RegExp(r'balance is\s+Ksh\s?([\d,]+(?:\.\d+)?)', caseSensitive: false);
  static final RegExp _cost = RegExp(
    r'transaction cost,?\s*Ksh\s?([\d,]+(?:\.\d+)?)',
    caseSensitive: false,
  );
  static final RegExp _date = RegExp(
    r'(\d{1,2})/(\d{1,2})/(\d{2,4}) at (\d{1,2}):(\d{2}) ?(AM|PM)',
    caseSensitive: false,
  );
  static final RegExp _trailingPhone = RegExp(r'\s+(?:\+?254|0)\d{8,9}$');

  static final RegExp _receivedFrom = RegExp(
    r'received\s+Ksh\s?[\d,.]+\s+from\s+(.+?)\s+on\s+\d',
    caseSensitive: false,
  );
  static final RegExp _paybill = RegExp(
    r'sent to (.+?) for account (.+?) on \d',
    caseSensitive: false,
  );
  static final RegExp _sentTo =
      RegExp(r'sent to (.+?) on \d', caseSensitive: false);
  static final RegExp _paidTo =
      RegExp(r'paid to (.+?)\.? on \d', caseSensitive: false);
  static final RegExp _withdrawFrom =
      RegExp(r'from (.+?) New M-PESA', caseSensitive: false);

  /// Parses a single message. Returns `null` if it is not recognised.
  static MpesaTransaction? parse(String sms) {
    final text = sms.replaceAll(RegExp(r'\s+'), ' ').trim();

    final code = _code.firstMatch(text)?.group(1);
    final amountText = _amount.firstMatch(text)?.group(1);
    final type = _detectType(text);
    if (code == null || amountText == null || type == null) return null;

    final counterparty = _counterparty(text, type);
    final balanceText = _balance.firstMatch(text)?.group(1);
    final costText = _cost.firstMatch(text)?.group(1);

    return MpesaTransaction(
      code: code,
      type: type,
      amount: _toDouble(amountText),
      counterparty: counterparty,
      date: _parseDate(text),
      category: Categorizer.categorize(type, counterparty),
      balance: balanceText == null ? null : _toDouble(balanceText),
      cost: costText == null ? null : _toDouble(costText),
    );
  }

  /// Parses a block of text that may contain several messages pasted together.
  static List<MpesaTransaction> parseAll(String text) {
    final starts = _code.allMatches(text).map((m) => m.start).toList();
    final results = <MpesaTransaction>[];
    for (var i = 0; i < starts.length; i++) {
      final end = i + 1 < starts.length ? starts[i + 1] : text.length;
      final tx = parse(text.substring(starts[i], end));
      if (tx != null) results.add(tx);
    }
    return results;
  }

  static TxType? _detectType(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('you have received')) return TxType.received;
    if (lower.contains('of airtime')) return TxType.airtime;
    if (lower.contains('withdraw')) return TxType.withdraw;
    if (lower.contains('paid to')) return TxType.buyGoods;
    if (_paybill.hasMatch(text)) return TxType.paybill;
    if (lower.contains('sent to')) return TxType.sent;
    return null;
  }

  static String _counterparty(String text, TxType type) {
    RegExpMatch? match;
    switch (type) {
      case TxType.received:
        match = _receivedFrom.firstMatch(text);
      case TxType.sent:
        match = _sentTo.firstMatch(text);
      case TxType.paybill:
        match = _paybill.firstMatch(text);
      case TxType.buyGoods:
        match = _paidTo.firstMatch(text);
      case TxType.withdraw:
        match = _withdrawFrom.firstMatch(text);
      case TxType.airtime:
        return 'Airtime';
    }
    final name = match?.group(1)?.replaceAll(_trailingPhone, '').trim();
    return (name == null || name.isEmpty) ? 'Unknown' : name;
  }

  static DateTime _parseDate(String text) {
    final m = _date.firstMatch(text);
    if (m == null) return DateTime.now();

    final day = int.parse(m.group(1)!);
    final month = int.parse(m.group(2)!);
    var year = int.parse(m.group(3)!);
    if (year < 100) year += 2000;

    var hour = int.parse(m.group(4)!) % 12;
    final minute = int.parse(m.group(5)!);
    if (m.group(6)!.toUpperCase() == 'PM') hour += 12;

    return DateTime(year, month, day, hour, minute);
  }

  static double _toDouble(String value) =>
      double.parse(value.replaceAll(',', ''));
}
