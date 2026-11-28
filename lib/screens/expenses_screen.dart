import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../services/insights_service.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  ExpenseCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    if (provider.loading)
      return const Center(child: CircularProgressIndicator());
    if (provider.expenses.isEmpty) return const EmptyState();

    final cs = Theme.of(context).colorScheme;
    final anomalyIds = InsightsService.detectAnomalies(provider.expenses)
        .map((a) => a.expense.id)
        .toSet();
    final items = provider.expenses
        .where((e) => _filter == null || e.category == _filter)
        .toList();

    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: const Text('الكل'),
                  selected: _filter == null,
                  onSelected: (_) => setState(() => _filter = null),
                ),
              ),
              for (final c in ExpenseCategory.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    avatar: Icon(c.icon, size: 16),
                    label: Text(c.label),
                    selected: _filter == c,
                    onSelected: (_) => setState(() => _filter = c),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('لا توجد مصاريف في هذه الفئة'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 110),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final e = items[i];
                    final flagged = anomalyIds.contains(e.id);
                    return Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.horizontal,
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: cs.errorContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Icon(Icons.delete, color: cs.onErrorContainer),
                      ),
                      onDismissed: (_) {
                        final messenger = ScaffoldMessenger.of(context);
                        final p = context.read<ExpenseProvider>();
                        p.remove(e.id);
                        messenger
                          ..clearSnackBars()
                          ..showSnackBar(SnackBar(
                            content: const Text('تم حذف المصروف'),
                            action: SnackBarAction(
                              label: 'تراجع',
                              onPressed: () => p.add(e),
                            ),
                          ));
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: AppCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: e.category.color,
                                child: Icon(e.category.icon,
                                    color: e.category.onColor, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.w700)),
                                    Text(
                                      '${e.category.label} · ${dayLabel(e.date)}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (flagged)
                                Padding(
                                  padding:
                                      const EdgeInsetsDirectional.only(end: 8),
                                  child: Tooltip(
                                    message: 'مبلغ غير معتاد لهذه الفئة',
                                    child: Icon(Icons.warning_amber_rounded,
                                        color: cs.error),
                                  ),
                                ),
                              Text(
                                money(e.amount),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
