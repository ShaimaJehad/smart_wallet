import 'dart:math';

import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../utils/format.dart';

/// نتيجة نموذج الانحدار الخطي لتوقع مصاريف الشهر القادم.
class Forecast {
  const Forecast({
    required this.value,
    required this.slope,
    required this.r2,
    required this.months,
    required this.history,
    required this.nextMonth,
  });

  final double value; // القيمة المتوقعة للشهر القادم
  final double slope; // ميل الاتجاه (تغيّر شهري تقريبي)
  final double r2; // جودة ملاءمة النموذج (0..1)
  final List<DateTime> months; // الأشهر المكتملة المستخدمة
  final List<double> history; // مجاميع الأشهر المكتملة
  final DateTime nextMonth;
}

class Anomaly {
  const Anomaly({required this.expense, required this.score, required this.median});

  final Expense expense;
  final double score; // Modified Z-score
  final double median; // الوسيط الطبيعي للفئة
}

enum InsightLevel { good, info, warning }

class Insight {
  const Insight(this.level, this.title, this.body, this.icon);

  final InsightLevel level;
  final String title;
  final String body;
  final IconData icon;
}

/// كل منطق التحليل هنا بدون أي اعتماد على الواجهة، لذلك يسهل اختباره.
class InsightsService {
  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// مجموع المصاريف لكل شهر من آخر [months] شهرًا (الأقدم أولًا).
  static Map<DateTime, double> monthlyTotals(
    List<Expense> expenses, {
    int months = 6,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    final result = <DateTime, double>{};
    for (var i = months - 1; i >= 0; i--) {
      result[DateTime(now.year, now.month - i)] = 0;
    }
    for (final e in expenses) {
      final key = DateTime(e.date.year, e.date.month);
      if (result.containsKey(key)) {
        result[key] = result[key]! + e.amount;
      }
    }
    return result;
  }

  static double totalForMonth(List<Expense> expenses, DateTime month) {
    var sum = 0.0;
    for (final e in expenses) {
      if (_sameMonth(e.date, month)) sum += e.amount;
    }
    return sum;
  }

  static Map<ExpenseCategory, double> categoryTotals(
    List<Expense> expenses,
    DateTime month,
  ) {
    final map = <ExpenseCategory, double>{};
    for (final e in expenses) {
      if (_sameMonth(e.date, month)) {
        map[e.category] = (map[e.category] ?? 0) + e.amount;
      }
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  /// إسقاط مصاريف الشهر الحالي حسب معدل الصرف اليومي حتى الآن.
  static double projectCurrentMonth(List<Expense> expenses, {DateTime? now}) {
    now ??= DateTime.now();
    final spent = totalForMonth(expenses, now);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    return spent / now.day * daysInMonth;
  }

  /// انحدار خطي بسيط (OLS) على مجاميع الأشهر المكتملة لتوقع الشهر القادم.
  /// يرجع null إذا كانت البيانات أقل من 3 أشهر.
  static Forecast? forecastNextMonth(List<Expense> expenses, {DateTime? now}) {
    now ??= DateTime.now();
    final totals = monthlyTotals(expenses, months: 7, now: now);
    final keys = totals.keys.toList();
    final completedKeys = keys.sublist(0, keys.length - 1); // نتجاهل الشهر الحالي الناقص
    final firstNonZero = completedKeys.indexWhere((k) => totals[k]! > 0);
    if (firstNonZero == -1) return null;

    final usedKeys = completedKeys.sublist(firstNonZero);
    final ys = usedKeys.map((k) => totals[k]!).toList();
    final n = ys.length;
    if (n < 3) return null;

    final xs = List<double>.generate(n, (i) => i.toDouble());
    final xMean = xs.reduce((a, b) => a + b) / n;
    final yMean = ys.reduce((a, b) => a + b) / n;

    var sxy = 0.0, sxx = 0.0, syy = 0.0;
    for (var i = 0; i < n; i++) {
      final dx = xs[i] - xMean;
      final dy = ys[i] - yMean;
      sxy += dx * dy;
      sxx += dx * dx;
      syy += dy * dy;
    }
    final double slope = sxx == 0 ? 0.0 : sxy / sxx;
    final double intercept = yMean - slope * xMean;
    final double r2 = (sxx == 0 || syy == 0) ? 0.0 : (sxy * sxy) / (sxx * syy);
    final predicted = max(0.0, intercept + slope * n);

    return Forecast(
      value: predicted,
      slope: slope,
      r2: r2,
      months: usedKeys,
      history: ys,
      nextMonth: DateTime(now.year, now.month + 1),
    );
  }

  static double _median(List<double> values) {
    final s = [...values]..sort();
    final mid = s.length ~/ 2;
    return s.length.isOdd ? s[mid] : (s[mid - 1] + s[mid]) / 2;
  }

  /// كشف العمليات غير المعتادة داخل كل فئة باستخدام Modified Z-score
  /// (الوسيط + MAD) لأنه أقل تأثرًا بالقيم الشاذة نفسها من المتوسط العادي.
  static List<Anomaly> detectAnomalies(
    List<Expense> expenses, {
    double threshold = 3.5,
    int minSamples = 5,
  }) {
    final byCategory = <ExpenseCategory, List<Expense>>{};
    for (final e in expenses) {
      byCategory.putIfAbsent(e.category, () => []).add(e);
    }

    final out = <Anomaly>[];
    byCategory.forEach((category, list) {
      if (list.length < minSamples) return;
      final amounts = list.map((e) => e.amount).toList();
      final med = _median(amounts);
      final mad = _median(amounts.map((a) => (a - med).abs()).toList());
      if (mad == 0) return;
      for (final e in list) {
        final score = 0.6745 * (e.amount - med) / mad;
        if (score >= threshold) {
          out.add(Anomaly(expense: e, score: score, median: med));
        }
      }
    });
    out.sort((a, b) => b.score.compareTo(a.score));
    return out;
  }

  /// رسائل الرؤى الجاهزة للعرض.
  static List<Insight> buildInsights(
    List<Expense> expenses, {
    required double budget,
    DateTime? now,
  }) {
    now ??= DateTime.now();
    final out = <Insight>[];
    if (expenses.isEmpty) return out;

    final spent = totalForMonth(expenses, now);
    final projected = projectCurrentMonth(expenses, now: now);

    if (budget > 0) {
      if (spent > budget) {
        out.add(Insight(
          InsightLevel.warning,
          'تم تجاوز الميزانية',
          'الصرف هذا الشهر ${money(spent)} من أصل ميزانية ${money(budget)}.',
          Icons.warning_amber_rounded,
        ));
      } else if (projected > budget) {
        out.add(Insight(
          InsightLevel.warning,
          'مسار الصرف أعلى من الميزانية',
          'بهذا المعدل سيصل الصرف إلى ${money(projected)} بنهاية الشهر، '
              'أي أعلى من الميزانية بـ ${money(projected - budget)}.',
          Icons.trending_up,
        ));
      } else {
        out.add(Insight(
          InsightLevel.good,
          'ضمن الميزانية',
          'المتوقع بنهاية الشهر ${money(projected)} من أصل ${money(budget)}.',
          Icons.check_circle_outline,
        ));
      }
    }

    final cur = categoryTotals(expenses, now);
    if (cur.isNotEmpty && spent > 0) {
      final top = cur.entries.first;
      final share = top.value / spent * 100;
      out.add(Insight(
        InsightLevel.info,
        'أكبر بند هذا الشهر: ${top.key.label}',
        '${money(top.value)} أي ${share.toStringAsFixed(0)}% من إجمالي الصرف.',
        top.key.icon,
      ));
    }

    // مقارنة وتيرة الصرف بالشهر الماضي لكل فئة (بعد أول أسبوع فقط لتجنب التضليل).
    if (now.day >= 7) {
      final prev = categoryTotals(expenses, DateTime(now.year, now.month - 1));
      final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
      ExpenseCategory? worst;
      var worstDiff = 0.0;
      double worstPace = 0, worstPrev = 0;
      cur.forEach((cat, value) {
        final before = prev[cat] ?? 0;
        final pace = value / now!.day * daysInMonth;
        if (before > 0 && pace > before * 1.25 && pace - before > worstDiff) {
          worst = cat;
          worstDiff = pace - before;
          worstPace = pace;
          worstPrev = before;
        }
      });
      if (worst != null) {
        final pct = (worstPace / worstPrev - 1) * 100;
        out.add(Insight(
          InsightLevel.warning,
          'ارتفاع في ${worst!.label}',
          'وتيرة الصرف الحالية ستصل إلى ${money(worstPace)} '
              '(أعلى بنسبة ${pct.toStringAsFixed(0)}% من الشهر الماضي).',
          Icons.arrow_circle_up,
        ));
      }
    }

    final f = forecastNextMonth(expenses, now: now);
    if (f != null) {
      final last = f.history.last;
      final change = last == 0 ? 0.0 : (f.value - last) / last * 100;
      if (f.r2 < 0.3) {
        out.add(const Insight(
          InsightLevel.info,
          'الاتجاه غير واضح',
          'المصاريف الشهرية متذبذبة، لذلك ثقة التوقع منخفضة.',
          Icons.show_chart,
        ));
      } else if (change > 10) {
        out.add(Insight(
          InsightLevel.warning,
          'اتجاه تصاعدي',
          'النموذج يتوقع ارتفاع الصرف الشهر القادم بنحو ${change.toStringAsFixed(0)}%.',
          Icons.trending_up,
        ));
      } else if (change < -10) {
        out.add(Insight(
          InsightLevel.good,
          'اتجاه تنازلي',
          'النموذج يتوقع انخفاض الصرف الشهر القادم بنحو ${change.abs().toStringAsFixed(0)}%.',
          Icons.trending_down,
        ));
      }
    }

    final cutoff = now.subtract(const Duration(days: 90));
    final recentAnomalies =
        detectAnomalies(expenses).where((a) => a.expense.date.isAfter(cutoff));
    if (recentAnomalies.isNotEmpty) {
      out.add(Insight(
        InsightLevel.warning,
        'عمليات غير معتادة',
        'تم رصد ${recentAnomalies.length} عملية أعلى بكثير من المعتاد في آخر 3 أشهر.',
        Icons.error_outline,
      ));
    }

    return out;
  }
}
