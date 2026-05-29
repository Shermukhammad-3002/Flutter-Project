import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../widgets/bob_screen.dart';
import '../widgets/custom_navbar.dart';
import '../routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isExpanded = false;
  final Map<String, bool> _revealedItems = {};

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  String selectedCategory = "Food";

  BoxDecoration customBoxDecoration() {
    return BoxDecoration(
      color: Colors.blue.shade50.withValues(alpha: 0.8),
      border: Border.all(color: Colors.blueGrey),
      borderRadius: BorderRadius.circular(20),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const CustomNavBar(currentIndex: 0),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/start_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildBalanceCard(),
                  _buildExpandableAdd(),
                  _buildChartCard(),
                  _buildRecentTransactions(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // balance
  Widget _buildBalanceCard() {
    final provider = Provider.of<ExpenseProvider>(context);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: customBoxDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("This Month"),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    provider.format(provider.totalSpent),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 40, width: 1, color: Colors.black),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text("Available"),
                const SizedBox(height: 5),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    provider.format(provider.remaining),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: provider.remaining < 0 ? Colors.red : Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // add expense
  Widget _buildExpandableAdd() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => isExpanded = !isExpanded),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: customBoxDecoration(),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add),
                  SizedBox(width: 10),
                  Text("Add Expense"),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(16),
              decoration: customBoxDecoration(),
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: "Title"),
                  ),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Amount"),
                  ),
                  const SizedBox(height: 10),
                  DropdownButton<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    items: ["Food", "Transport", "Shopping"]
                        .map((cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            ))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => selectedCategory = value!),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final title = titleController.text.trim();
                      final amount = double.tryParse(amountController.text);
                      if (title.isEmpty || amount == null) return;

                      final provider =
                          Provider.of<ExpenseProvider>(context, listen: false);

                      final decision = provider.addExpense(
                        Expense(
                          id: provider.generateId(),
                          title: title,
                          amount: amount,
                          category: selectedCategory,
                          date: DateTime.now(),
                        ),
                      );

                      titleController.clear();
                      amountController.clear();
                      setState(() => isExpanded = false);

                      if (decision.shouldShow && decision.mood != BobMood.none) {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            opaque: false,
                            barrierColor: Colors.transparent,
                            pageBuilder: (_, __, ___) =>
                                BobScreen(mood: decision.mood),
                          ),
                        );
                      }
                    },
                    child: const Text("Save"),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // bar chart
  Widget _buildChartCard() {
    final provider = Provider.of<ExpenseProvider>(context);
    final List<double> weeklyData = List.filled(7, 0);

    for (var e in provider.expenses) {
      weeklyData[e.date.weekday - 1] += e.amount;
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      height: 220,
      decoration: customBoxDecoration(),
      child: BarChart(
        BarChartData(
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (v, _) {
                  const days = ["M", "T", "W", "T", "F", "S", "S"];
                  return Text(days[v.toInt()]);
                },
              ),
            ),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: false),
          barGroups: List.generate(7, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(toY: weeklyData[i], width: 20, color: Colors.black)
              ],
            );
          }),
        ),
      ),
    );
  }

  
  // recent transactions
  Widget _buildRecentTransactions() {
    final provider = Provider.of<ExpenseProvider>(context);
    // expenses is already sorted newest-first by the provider
    final recent = provider.expenses.take(3).toList();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: customBoxDecoration(),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Recent Transactions",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          ...recent.map((e) => _transactionItem(e)),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.transactions),
            child: const Text("More"),
          ),
        ],
      ),
    );
  }

  // transaction item 
  Widget _transactionItem(Expense e) {
    final provider = Provider.of<ExpenseProvider>(context);
    final isRevealed = _revealedItems[e.id] ?? false;
    final actionBg = Colors.blue.shade50.withValues(alpha: 0.95);

    IconData icon;
    switch (e.category) {
      case "Transport": icon = Icons.directions_car; break;
      case "Shopping":  icon = Icons.shopping_bag;   break;
      case "TopUp":     icon = Icons.savings;         break;
      default:          icon = Icons.fastfood;
    }

    return GestureDetector(
      onTap: () => setState(() => _revealedItems[e.id] = !isRevealed),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(icon),
                  const SizedBox(width: 10),
                  Expanded(child: Text(e.title)),
                  Text(provider.format(e.amount)),
                ],
              ),
            ),
            if (isRevealed)
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 12, bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    _deleteButton(e, provider),
                    const SizedBox(width: 8),
                    _editButton(e, provider, actionBg),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _deleteButton(Expense e, ExpenseProvider provider) {
    return GestureDetector(
      onTap: () {
        setState(() => _revealedItems.remove(e.id));
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text("Delete transaction?"),
            content: Text("\"${e.title}\" will be removed."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  provider.deleteExpense(e.id);
                  Navigator.pop(context);
                },
                child: const Text("Delete", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      child: _actionBox(
        Colors.blue.shade50.withValues(alpha: 0.95),
        const Icon(Icons.delete_outline, color: Colors.red),
      ),
    );
  }

  Widget _editButton(Expense e, ExpenseProvider provider, Color actionBg) {
    return GestureDetector(
      onTap: () {
        setState(() => _revealedItems[e.id] = false);
        _showEditDialog(e, provider);
      },
      child: _actionBox(actionBg, const Icon(Icons.edit_outlined, color: Colors.blueGrey)),
    );
  }

  Widget _actionBox(Color bg, Widget icon) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blueGrey),
      ),
      child: icon,
    );
  }

  void _showEditDialog(Expense e, ExpenseProvider provider) {
    final titleCtrl = TextEditingController(text: e.title);
    final amountCtrl = TextEditingController(text: e.amount.abs().toString());
    String selectedCategory = e.category == "TopUp" ? "Food" : e.category;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50.withValues(alpha: 0.97),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blueGrey),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Edit Transaction",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: "Title"),
                ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Amount"),
                ),
                const SizedBox(height: 10),
                DropdownButton<String>(
                  value: selectedCategory,
                  isExpanded: true,
                  items: ["Food", "Transport", "Shopping"]
                      .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => selectedCategory = val!),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text("Cancel"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final newTitle = titleCtrl.text.trim();
                        final newAmount = double.tryParse(amountCtrl.text);
                        if (newTitle.isEmpty || newAmount == null) return;

                        final finalAmount = e.amount < 0
                            ? -newAmount.abs()
                            : newAmount.abs();

                        provider.updateExpense(
                          e.id,
                          Expense(
                            id: e.id,
                            title: newTitle,
                            amount: finalAmount,
                            category: selectedCategory,
                            date: e.date,
                          ),
                        );
                        Navigator.pop(ctx);
                      },
                      child: const Text("Save"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}