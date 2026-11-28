import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../services/insights_service.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// أعمدة المصاريف الشهرية + عمود التوقع بلون مختلف.
class MonthlyBarChart extends StatelessWidget {
  const MonthlyBarChart({super.key, required this.totals, this.forecast});

  final Map<DateTime, double> totals;
  final double? forecast;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall;
    final months = totals.keys.toList();
    final values = totals.values.toList();
    final all = [...values, if (forecast != null) forecast!];
    final maxY = max(1.0, all.reduce(max)) * 1.2;

    BarChartRodData rod(double y, Color c, {BorderSide? side}) =>
        BarChartRodData(
          toY: y,
          width: 18,
          color: c,
          borderRadius: BorderRadius.circular(6),
          borderSide: side ?? BorderSide.none,
        );

    final groups = <BarChartGroupData>[
      for (var i = 0; i < values.length; i++)
        BarChartGroupData(x: i, barRods: [rod(values[i], cs.primary)]),
      if (forecast != null)
        BarChartGroupData(
          x: values.length,
          barRods: [
            rod(
              forecast!,
              cs.tertiary,
              side: cs.brightness == Brightness.light
                  ? const BorderSide(color: AppTheme.navy, width: 1.5)
                  : null,
            ),
          ],
        ),
    ];

    return SizedBox(
      height: 210,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            alignment: BarChartAlignment.spaceAround,
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    final label =
                        i < months.length ? monthShort(months[i]) : 'توقع';
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(label, style: labelStyle),
                    );
                  },
                ),
              ),
            ),
            barGroups: groups,
          ),
        ),
      ),
    );
  }
}

/// دونات توزيع الفئات + مفتاح الألوان.
class CategoryDonut extends StatelessWidget {
  const CategoryDonut({super.key, required this.totals});

  final Map<ExpenseCategory, double> totals;

  @override
  Widget build(BuildContext context) {
    final sum = totals.values.fold<double>(0, (a, b) => a + b);
    if (sum == 0) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 56,
                  sections: [
                    for (final e in totals.entries)
                      PieChartSectionData(
                        value: e.value,
                        color: e.key.color,
                        radius: 46,
                        title: e.value / sum >= 0.08
                            ? '${(e.value / sum * 100).toStringAsFixed(0)}%'
                            : '',
                        titleStyle: TextStyle(
                          color: e.key.onColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('الإجمالي', style: text.labelSmall),
                  Text(
                    money(sum),
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          children: [
            for (final e in totals.entries)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: e.key.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                        width: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('${e.key.label} · ${money(e.value)}',
                      style: text.bodySmall),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// خط المصاريف الفعلية + مقطع منقّط للتوقع.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({super.key, required this.forecast});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall;
    final forecastColor =
        cs.brightness == Brightness.dark ? cs.tertiary : AppTheme.navy;
    final ys = forecast.history;
    final n = ys.length;
    final maxY = max(ys.reduce(max), forecast.value) * 1.25;

    final actual = [for (var i = 0; i < n; i++) FlSpot(i.toDouble(), ys[i])];
    final predicted = [
      FlSpot((n - 1).toDouble(), ys.last),
      FlSpot(n.toDouble(), forecast.value),
    ];

    return SizedBox(
      height: 210,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LineChart(
          LineChartData(
            minY: 0,
            maxY: maxY,
            minX: 0,
            maxX: n.toDouble(),
            gridData: const FlGridData(show: true, drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (value != i.toDouble()) return const SizedBox.shrink();
                    final label = i < n
                        ? monthShort(forecast.months[i])
                        : monthShort(forecast.nextMonth);
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(label, style: labelStyle),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: actual,
                isCurved: true,
                barWidth: 3,
                color: cs.primary,
                dotData: const FlDotData(show: true),
              ),
              LineChartBarData(
                spots: predicted,
                barWidth: 3,
                dashArray: [6, 5],
                color: forecastColor,
                dotData: const FlDotData(show: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
