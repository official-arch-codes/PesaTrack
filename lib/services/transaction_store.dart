import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mpesa_transaction.dart';

/// Keeps transactions in memory and saves them on the device.
/// Nothing is ever sent over the network.
class TransactionStore extends ChangeNotifier {
  TransactionStore(this._prefs) {
    _load();
  }

  static const String _key = 'transactions_v1';

  final SharedPreferences _prefs;
  final List<MpesaTransaction> _items = [];

  List<MpesaTransaction> get items => List.unmodifiable(_items);

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      _items
        ..clear()
        ..addAll(
          list.map(
            (e) => MpesaTransaction.fromJson(e as Map<String, dynamic>),
          ),
        );
    } catch (_) {
      _items.clear();
    }
  }

  Future<void> _save() => _prefs.setString(
        _key,
        jsonEncode(_items.map((t) => t.toJson()).toList()),
      );

  /// Adds transactions, skipping ones already stored. Returns how many were new.
  Future<int> addAll(Iterable<MpesaTransaction> transactions) async {
    final known = _items.map((t) => t.code).toSet();
    var added = 0;
    for (final tx in transactions) {
      if (known.add(tx.code)) {
        _items.add(tx);
        added++;
      }
    }
    if (added > 0) {
      _items.sort((a, b) => b.date.compareTo(a.date));
      await _save();
      notifyListeners();
    }
    return added;
  }

  Future<void> remove(String code) async {
    _items.removeWhere((t) => t.code == code);
    await _save();
    notifyListeners();
  }

  bool _isThisMonth(MpesaTransaction t) {
    final now = DateTime.now();
    return t.date.year == now.year && t.date.month == now.month;
  }

  double get spentThisMonth => _items
      .where((t) => !t.isIncome && _isThisMonth(t))
      .fold(0.0, (sum, t) => sum + t.amount + (t.cost ?? 0));

  double get receivedThisMonth => _items
      .where((t) => t.isIncome && _isThisMonth(t))
      .fold(0.0, (sum, t) => sum + t.amount);

  /// Spending this month grouped by category, largest first.
  List<MapEntry<String, double>> get spendingByCategoryThisMonth {
    final totals = <String, double>{};
    for (final t in _items) {
      if (t.isIncome || !_isThisMonth(t)) continue;
      totals.update(t.category, (v) => v + t.amount, ifAbsent: () => t.amount);
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }
}
