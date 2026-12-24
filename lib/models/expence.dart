import 'package:flutter/material.dart';

/// One expense (or income) entry shown in the list.
class Expense {
  final String title;
  final double amount; // positive = income, negative = expense
  final String category;
  final IconData icon;
  final Color color;

  const Expense({
    required this.title,
    required this.amount,
    required this.category,
    required this.icon,
    required this.color,
  });

  bool get isIncome => amount > 0;
}

/// Sample data so the UI looks real without a backend.
/// Later this list can come from a database or an API.
final List<Expense> sampleExpenses = [
  const Expense(
    title: 'Monthly Allowance',
    amount: 1500,
    category: 'Income',
    icon: Icons.account_balance_wallet,
    color: Colors.green,
  ),
  const Expense(
    title: 'Groceries',
    amount: -180,
    category: 'Food',
    icon: Icons.shopping_cart,
    color: Colors.orange,
  ),
  const Expense(
    title: 'Trotro Fare',
    amount: -45,
    category: 'Transport',
    icon: Icons.directions_bus,
    color: Colors.blue,
  ),
  const Expense(
    title: 'Data Bundle',
    amount: -60,
    category: 'Bills',
    icon: Icons.wifi,
    color: Colors.purple,
  ),
  const Expense(
    title: 'Textbook',
    amount: -120,
    category: 'School',
    icon: Icons.menu_book,
    color: Colors.teal,
  ),
  const Expense(
    title: 'Lunch with Friends',
    amount: -85,
    category: 'Food',
    icon: Icons.restaurant,
    color: Colors.orange,
  ),
];
