import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _kExpenses = 'expenses_v1';
  static const _kBudget = 'budget_v1';

  List<Expense> loadExpenses() {
    final raw = _prefs.getString(_kExpenses);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Expense.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveExpenses(List<Expense> expenses) => _prefs.setString(
        _kExpenses,
        jsonEncode(expenses.map((e) => e.toJson()).toList()),
      );

  double loadBudget() => _prefs.getDouble(_kBudget) ?? 0;

  Future<void> saveBudget(double value) => _prefs.setDouble(_kBudget, value);
}
