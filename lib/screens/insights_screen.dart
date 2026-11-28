import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../services/insights_service.dart';
import '../utils/format.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    if (provider.loading)
      return const Center(child: CircularProgressIndicator());
    if (provider.expenses.isEmpty) return const EmptyState();

    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final expenses = provider.expenses;
    final forecast = InsightsService.forecastNextMonth(expenses);
    final insights =
        InsightsService.buildInsights(expenses, budget: provider.budget);
    final anomalies = InsightsService.detectAnomalies(expenses);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        AppCard(
          child: forecast == null
              ? const Text(
                  'يحتاج النموذج إلى بيانات 3 أشهر مكتملة على الأقل ليبدأ بالتوقع.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_graph, color: cs.primary),
                        const SizedBox(width: 8),
                        Text('توقع ${monthName(forecast.nextMonth)}',
                            style: text.titleSmall),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      money(forecast.value),
                      style: text.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'تغيّر شهري تقريبي ${forecast.slope >= 0 ? '+' : '-'}${money(forecast.slope.abs())} · '
                      'دقة النموذج R² = ${forecast.r2.toStringAsFixed(2)}',
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    TrendLineChart(forecast: forecast),
                    const SizedBox(height: 4),
                    Text(
                      'الخط المنقّط هو التوقع بالانحدار الخطي على الأشهر المكتملة.',
                      style: text.labelSmall,
                    ),
                  ],
                ),
        ),
        const SectionTitle('رؤى ذكية'),
        if (insights.isEmpty)
          const AppCard(child: Text('لا توجد رؤى بعد، أضف المزيد من المصاريف.'))
        else
          for (final i in insights)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _InsightTile(insight: i),
            ),
        const SectionTitle('عمليات غير معتادة'),
        if (anomalies.isEmpty)
          const AppCard(child: Text('لم يُرصد شيء غير معتاد. '))
        else
          for (final a in anomalies.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: cs.errorContainer,
                      child: Icon(a.expense.category.icon,
                          color: cs.onErrorContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.expense.title,
                              style: text.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          Text(
                            '${money(a.expense.amount)} مقابل معتاد ~${money(a.median)} في «${a.expense.category.label}»',
                            style: text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _InsightTile extends StatelessWidget {
  const _InsightTile({required this.insight});

  final Insight insight;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final (bg, fg) = switch (insight.level) {
      InsightLevel.good => (cs.primaryContainer, cs.onPrimaryContainer),
      InsightLevel.warning => (cs.errorContainer, cs.onErrorContainer),
      InsightLevel.info => (cs.secondaryContainer, cs.onSecondaryContainer),
    };
    return Container(
      padding: const EdgeInsets.all(16),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(insight.icon, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title,
                    style: text.titleSmall
                        ?.copyWith(color: fg, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(insight.body, style: text.bodyMedium?.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
