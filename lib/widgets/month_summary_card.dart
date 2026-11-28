import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

class MonthSummaryCard extends StatelessWidget {
  const MonthSummaryCard({
    super.key,
    required this.month,
    required this.spent,
    required this.projected,
    required this.budget,
  });

  final DateTime month;
  final double spent;
  final double projected;
  final double budget;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hasBudget = budget > 0;
    final ratio = hasBudget ? (spent / budget).clamp(0.0, 1.0).toDouble() : 0.0;
    final over = hasBudget && spent > budget;
    const fg = Colors.white;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppTheme.gradientStart, AppTheme.gradientEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('مصاريف ${monthName(month)}',
              style: text.titleSmall?.copyWith(color: fg)),
          const SizedBox(height: 6),
          Text(
            money(spent),
            style: text.displaySmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          if (hasBudget) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 10,
                backgroundColor: const Color.fromRGBO(255, 255, 255, 0.22),
                valueColor: AlwaysStoppedAnimation(
                  over ? const Color(0xFFFF8A9B) : AppTheme.lime,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              over
                  ? 'تجاوزت الميزانية (${money(budget)})'
                  : 'المتبقي ${money(budget - spent)} من ${money(budget)}',
              style: text.bodySmall?.copyWith(color: fg),
            ),
          ] else
            Text(
              'حدّد ميزانية شهرية من القائمة لتتابع تقدمك',
              style: text.bodySmall?.copyWith(color: fg),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.auto_graph, size: 18, color: AppTheme.lime),
              const SizedBox(width: 6),
              Text(
                'المتوقع بنهاية الشهر: ${money(projected)}',
                style: text.bodyMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
