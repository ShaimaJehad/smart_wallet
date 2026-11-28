import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/format.dart';
import 'add_expense_sheet.dart';
import 'dashboard_screen.dart';
import 'expenses_screen.dart';
import 'insights_screen.dart';

enum _MenuAction { budget, demo, clear }

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = ['مصروفي الذكي', 'المصاريف', 'الرؤى'];

  Future<bool> _confirm(String message) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('متابعة')),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _setBudget() async {
    final provider = context.read<ExpenseProvider>();
    final ctrl = TextEditingController(
      text: provider.budget > 0 ? provider.budget.round().toString() : '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الميزانية الشهرية'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: currencySymbol),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, parseAmount(ctrl.text) ?? 0),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null) await provider.setBudget(result);
  }

  Future<void> _onMenu(_MenuAction action) async {
    final provider = context.read<ExpenseProvider>();
    switch (action) {
      case _MenuAction.budget:
        await _setBudget();
      case _MenuAction.demo:
        if (provider.expenses.isEmpty ||
            await _confirm('سيتم استبدال المصاريف الحالية ببيانات تجريبية.')) {
          await provider.loadDemoData();
        }
      case _MenuAction.clear:
        if (await _confirm('حذف كل المصاريف نهائيًا؟')) {
          await provider.clearAll();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index], style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: _onMenu,
            itemBuilder: (_) => const [
              PopupMenuItem(value: _MenuAction.budget, child: Text('تحديد الميزانية')),
              PopupMenuItem(value: _MenuAction.demo, child: Text('بيانات تجريبية')),
              PopupMenuItem(value: _MenuAction.clear, child: Text('حذف كل البيانات')),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          DashboardScreen(),
          ExpensesScreen(),
          InsightsScreen(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddExpenseSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة مصروف'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'المصاريف'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), selectedIcon: Icon(Icons.auto_awesome), label: 'الرؤى'),
        ],
      ),
    );
  }
}
