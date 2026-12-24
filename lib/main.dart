import 'package:flutter/material.dart';

import'models/expence.dart';

void main() => runApp(const ExpenseTrackerApp());

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Expense> _expenses = List.of(sampleExpenses);

  double get _balance =>
      _expenses.fold(0, (sum, expense) => sum + expense.amount);

  double get _income => _expenses
      .where((e) => e.isIncome)
      .fold(0, (sum, expense) => sum + expense.amount);

  double get _spending => _expenses
      .where((e) => !e.isIncome)
      .fold(0, (sum, expense) => sum + expense.amount.abs());

  String _money(double value) => 'GH₵ ${value.toStringAsFixed(2)}';

  /// Opens a form to add money in (income) or money out (expense).
  /// Income is stored as a positive amount, expense as negative,
  /// so the balance is simply the sum of every entry.
  void _addTransaction() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    bool isIncome = false;
    String category = 'Food';
    String? errorText;

    const categories = <String, (IconData, Color)>{
      'Food': (Icons.restaurant, Colors.orange),
      'Transport': (Icons.directions_bus, Colors.blue),
      'School': (Icons.menu_book, Colors.teal),
      'Bills': (Icons.wifi, Colors.purple),
      'Shopping': (Icons.shopping_cart, Colors.pink),
      'General': (Icons.receipt_long, Colors.grey),
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        // StatefulBuilder lets the Expense/Income toggle update
        // inside the bottom sheet.
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isIncome ? 'Add Money' : 'Add Expense',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Toggle: money out (expense) or money in (income)
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Expense'),
                        icon: Icon(Icons.arrow_upward),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Income'),
                        icon: Icon(Icons.arrow_downward),
                      ),
                    ],
                    selected: {isIncome},
                    onSelectionChanged: (selection) {
                      setSheetState(() => isIncome = selection.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'Title',
                      hintText: isIncome
                          ? 'e.g. Monthly Allowance'
                          : 'e.g. Groceries',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount (GH₵)',
                      hintText: 'e.g. 500',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (!isIncome) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final name in categories.keys)
                          DropdownMenuItem(value: name, child: Text(name)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => category = value);
                        }
                      },
                    ),
                  ],
                  if (errorText != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      errorText!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final title = titleController.text.trim();
                      final amount = double.tryParse(amountController.text);
                      if (title.isEmpty || amount == null || amount <= 0) {
                        setSheetState(() {
                          errorText =
                              'Enter a title and an amount greater than 0.';
                        });
                        return;
                      }

                      setState(() {
                        _expenses.insert(
                          0,
                          Expense(
                            title: title,
                            // Income adds to the balance,
                            // expense is deducted from it.
                            amount: isIncome ? amount : -amount,
                            category: isIncome ? 'Income' : category,
                            icon: isIncome
                                ? Icons.account_balance_wallet
                                : categories[category]!.$1,
                            color: isIncome
                                ? Colors.green
                                : categories[category]!.$2,
                          ),
                        );
                      });
                      Navigator.pop(context);
                    },
                    child: Text(isIncome ? 'Add Money' : 'Save Expense'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTransaction,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Balance card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.teal, Color.fromARGB(255, 97, 200, 176)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Balance',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  _money(_balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Summary(label: 'Income', value: _money(_income)),
                    _Summary(label: 'Spending', value: _money(_spending)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Recent Transactions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Swipe a transaction left to delete it.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 12),
          // Transaction list
          for (final expense in _expenses)
            Dismissible(
              key: ObjectKey(expense),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (_) {
                setState(() => _expenses.remove(expense));
              },
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: expense.color.withOpacity(0.15),
                    child: Icon(expense.icon, color: expense.color),
                  ),
                  title: Text(expense.title),
                  subtitle: Text(expense.category),
                  trailing: Text(
                    '${expense.isIncome ? '+' : '-'} ${_money(expense.amount.abs())}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: expense.isIncome ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final String label;
  final String value;

  const _Summary({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
