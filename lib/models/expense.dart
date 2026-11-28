import 'package:flutter/material.dart';

enum ExpenseCategory {
  food('طعام', Icons.restaurant, Color(0xFFD4F53C)), // Lime
  transport('مواصلات', Icons.directions_bus, Color(0xFF2F5BFF)), // Royal
  bills('فواتير', Icons.receipt_long, Color(0xFF081A5C)), // Navy
  shopping('تسوق', Icons.shopping_bag, Color(0xFF7C9BFF)), // Royal فاتح
  health('صحة', Icons.favorite, Color(0xFFB8C7FF)), // Periwinkle
  education('تعليم', Icons.school, Color(0xFF3D4A7A)), // Slate Navy
  fun('ترفيه', Icons.movie, Color(0xFFEAFB8F)), // Lime فاتح
  other('أخرى', Icons.category, Color(0xFF8A94B8)); // رمادي أزرق

  const ExpenseCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  /// لون النص/الأيقونة فوق لون الفئة: Ink على الألوان الفاتحة، أبيض على الغامقة.
  Color get onColor =>
      color.computeLuminance() > 0.5 ? const Color(0xFF0B0F14) : Colors.white;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String? note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category.name,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: ExpenseCategory.values.firstWhere(
          (c) => c.name == json['category'],
          orElse: () => ExpenseCategory.other,
        ),
        date: DateTime.parse(json['date'] as String),
        note: json['note'] as String?,
      );
}
