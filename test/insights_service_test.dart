import 'package:flutter_test/flutter_test.dart';
import 'package:smart_wallet/models/expense.dart';
import 'package:smart_wallet/services/insights_service.dart';

Expense _e(String id, double amount, DateTime date,
        [ExpenseCategory c = ExpenseCategory.food]) =>
    Expense(id: id, title: id, amount: amount, category: c, date: date);

void main() {
  final now = DateTime(2026, 11, 15);

  test('monthlyTotals يجمع كل شهر بشكل صحيح', () {
    final expenses = [
      _e('a', 100, DateTime(2026, 11, 2)),
      _e('b', 50, DateTime(2026, 11, 10)),
      _e('c', 70, DateTime(2026, 10, 5)),
    ];
    final totals = InsightsService.monthlyTotals(expenses, months: 3, now: now);
    expect(totals[DateTime(2026, 11)], 150);
    expect(totals[DateTime(2026, 10)], 70);
    expect(totals[DateTime(2026, 9)], 0);
  });

  test('forecastNextMonth يتوقع اتجاهًا خطيًا تامًا', () {
    final expenses = [
      for (var i = 0; i < 6; i++) _e('m$i', 100.0 * (i + 1), DateTime(2026, 5 + i, 10)),
    ];
    final f = InsightsService.forecastNextMonth(expenses, now: now)!;
    expect(f.value, closeTo(700, 0.001));
    expect(f.slope, closeTo(100, 0.001));
    expect(f.r2, closeTo(1, 0.001));
  });

  test('forecastNextMonth يرجع null إذا البيانات قليلة', () {
    final expenses = [_e('a', 100, DateTime(2026, 10, 1))];
    expect(InsightsService.forecastNextMonth(expenses, now: now), isNull);
  });

  test('detectAnomalies يلتقط القيمة الشاذة فقط', () {
    final expenses = [
      for (final v in [10.0, 11.0, 9.0, 10.0, 12.0, 10.0])
        _e('n$v${v.hashCode}', v, DateTime(2026, 11, 1)),
      _e('outlier', 100, DateTime(2026, 11, 3)),
    ];
    final result = InsightsService.detectAnomalies(expenses);
    expect(result.length, 1);
    expect(result.first.expense.id, 'outlier');
  });

  test('projectCurrentMonth يسقط الصرف على باقي الشهر', () {
    final expenses = [_e('a', 150, DateTime(2026, 11, 3))];
    // 150 خلال 15 يومًا → 300 لشهر من 30 يومًا
    expect(InsightsService.projectCurrentMonth(expenses, now: now), closeTo(300, 0.001));
  });
}
