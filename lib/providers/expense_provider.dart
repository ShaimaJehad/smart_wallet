import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import '../services/storage_service.dart';

class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider(this._storage);

  final StorageService _storage;

  List<Expense> _expenses = [];
  double _budget = 0;
  bool _loading = true;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  double get budget => _budget;
  bool get loading => _loading;

  Future<void> load() async {
    _expenses = _storage.loadExpenses()..sort((a, b) => b.date.compareTo(a.date));
    _budget = _storage.loadBudget();
    _loading = false;
    notifyListeners();
  }

  Future<void> add(Expense expense) async {
    _expenses = [..._expenses, expense]..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }

  Future<void> remove(String id) async {
    _expenses = _expenses.where((e) => e.id != id).toList();
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }

  Future<void> setBudget(double value) async {
    _budget = value;
    notifyListeners();
    await _storage.saveBudget(value);
  }

  Future<void> clearAll() async {
    _expenses = [];
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }

  /// بيانات تجريبية لـ 6 أشهر (اتجاه تصاعدي + قيم شاذة) لتجربة التطبيق وأخذ لقطات الشاشة.
  Future<void> loadDemoData() async {
    final rnd = Random(7);
    final now = DateTime.now();

    // لكل فئة: [عدد العمليات الشهرية، المبلغ الأساسي]
    const plan = <ExpenseCategory, List<double>>{
      ExpenseCategory.food: [14, 28],
      ExpenseCategory.transport: [10, 12],
      ExpenseCategory.bills: [3, 120],
      ExpenseCategory.shopping: [5, 70],
      ExpenseCategory.health: [3, 45],
      ExpenseCategory.education: [2, 60],
      ExpenseCategory.fun: [4, 35],
    };
    const titles = <ExpenseCategory, List<String>>{
      ExpenseCategory.food: ['بقالة', 'مطعم', 'قهوة', 'خضار وفواكه'],
      ExpenseCategory.transport: ['أجرة', 'وقود', 'مواصلات'],
      ExpenseCategory.bills: ['فاتورة كهرباء', 'اشتراك إنترنت', 'فاتورة جوال'],
      ExpenseCategory.shopping: ['ملابس', 'أدوات منزلية', 'هدية'],
      ExpenseCategory.health: ['صيدلية', 'كشفية طبيب'],
      ExpenseCategory.education: ['كتب', 'دورة أونلاين'],
      ExpenseCategory.fun: ['سينما', 'خروجة', 'ألعاب'],
    };

    final list = <Expense>[];
    for (var m = 5; m >= 0; m--) {
      final monthDate = DateTime(now.year, now.month - m);
      final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;
      final maxDay = m == 0 ? now.day : daysInMonth;
      final growth = 1 + (5 - m) * 0.06;

      plan.forEach((category, cfg) {
        final scale = m == 0 ? maxDay / daysInMonth : 1.0;
        final count = max(1, (cfg[0] * scale).round());
        for (var i = 0; i < count; i++) {
          final day = 1 + rnd.nextInt(maxDay);
          final raw = cfg[1] * growth * (0.6 + rnd.nextDouble() * 0.9);
          final options = titles[category]!;
          list.add(Expense(
            id: 'demo_${m}_${category.name}_$i',
            title: options[rnd.nextInt(options.length)],
            amount: (raw * 2).round() / 2,
            category: category,
            date: DateTime(monthDate.year, monthDate.month, day),
          ));
        }
      });
    }

    // قيمتان شاذتان ليظهر كاشف الشذوذ
    list.add(Expense(
      id: 'demo_outlier_1',
      title: 'فاتورة كهرباء طارئة',
      amount: 640,
      category: ExpenseCategory.bills,
      date: DateTime(now.year, now.month - 2, 12),
    ));
    list.add(Expense(
      id: 'demo_outlier_2',
      title: 'وليمة عائلية',
      amount: 380,
      category: ExpenseCategory.food,
      date: DateTime(now.year, now.month - 1, 20),
    ));

    list.sort((a, b) => b.date.compareTo(a.date));
    _expenses = list;
    if (_budget == 0) {
      _budget = 1800;
      await _storage.saveBudget(_budget);
    }
    notifyListeners();
    await _storage.saveExpenses(_expenses);
  }
}
