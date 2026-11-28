import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../services/insights_service.dart';
import '../utils/format.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/month_summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    if (provider.loading) return const Center(child: CircularProgressIndicator());
    if (provider.expenses.isEmpty) return const EmptyState();

    final now = DateTime.now();
    final expenses = provider.expenses;
    final spent = InsightsService.totalForMonth(expenses, now);
    final projected = InsightsService.projectCurrentMonth(expenses, now: now);
    final totals = InsightsService.monthlyTotals(expenses, months: 6, now: now);
    final categories = InsightsService.categoryTotals(expenses, now);
    final forecast = InsightsService.forecastNextMonth(expenses, now: now);
    final monthCount = expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        MonthSummaryCard(
          month: now,
          spent: spent,
          projected: projected,
          budget: provider.budget,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                icon: Icons.today,
                label: 'متوسط يومي',
                value: money(spent / now.day),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniStat(
                icon: Icons.receipt,
                label: 'عدد العمليات',
                value: '$monthCount',
              ),
            ),
          ],
        ),
        const SectionTitle('آخر 6 أشهر'),
        AppCard(
          child: MonthlyBarChart(totals: totals, forecast: forecast?.value),
        ),
        const SectionTitle('توزيع هذا الشهر'),
        AppCard(
          child: categories.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('لا توجد مصاريف هذا الشهر بعد.'),
                )
              : CategoryDonut(totals: categories),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: cs.primaryContainer,
            child: Icon(icon, color: cs.onPrimaryContainer, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodySmall),
                Text(value,
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
