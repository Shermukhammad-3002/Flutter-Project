import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense.dart';
import '../widgets/custom_navbar.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  bool isSearchExpanded = false;
  bool isAddExpanded = false;
  final Map<String, bool> _revealedItems = {};

  final TextEditingController searchTitleController = TextEditingController();
  final TextEditingController searchAmountController = TextEditingController();
  final TextEditingController addTitleController = TextEditingController();
  final TextEditingController addAmountController = TextEditingController();

  String selectedCategory = "Food";

  BoxDecoration customBox() {
    return BoxDecoration(
      color: Colors.blue.shade50.withValues(alpha: 0.8),
      border: Border.all(color: Colors.blueGrey),
      borderRadius: BorderRadius.circular(20),
    );
  }

  @override
  void dispose() {
    searchTitleController.dispose();
    searchAmountController.dispose();
    addTitleController.dispose();
    addAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);

    // expenses is already newest-first — no reversal needed
    final filtered = provider.expenses.where((e) {
      final titleMatch = searchTitleController.text.isEmpty ||
          e.title.toLowerCase().contains(searchTitleController.text.toLowerCase());
      final amountMatch = searchAmountController.text.isEmpty ||
          e.amount.toString() == searchAmountController.text;
      return titleMatch && amountMatch;
    }).toList();

    return Scaffold(
      bottomNavigationBar: const CustomNavBar(currentIndex: 1),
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/home'),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50.withValues(alpha: 0.8),
                          border: Border.all(color: Colors.blueGrey),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    width: double.infinity,
                    decoration: customBox(),
                    child: const Center(
                      child: Text(
                        "Transaction History",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () =>
                        setState(() => isSearchExpanded = !isSearchExpanded),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: customBox(),
                      child: const Center(child: Text("Search")),
                    ),
                  ),
                  if (isSearchExpanded)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: customBox(),
                      child: Column(
                        children: [
                          TextField(
                            controller: searchTitleController,
                            decoration: const InputDecoration(labelText: "Title"),
                            onChanged: (_) => setState(() {}),
                          ),
                          TextField(
                            controller: searchAmountController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: "Amount"),
                            onChanged: (_) => setState(() {}),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => setState(() => isAddExpanded = !isAddExpanded),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: customBox(),
                      child: const Center(child: Text("Add Expense")),
                    ),
                  ),
                  if (isAddExpanded)
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: customBox(),
                      child: Column(
                        children: [
                          TextField(
                            controller: addTitleController,
                            decoration: const InputDecoration(labelText: "Title"),
                          ),
                          TextField(
                            controller: addAmountController,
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
                              final title = addTitleController.text.trim();
                              final amount =
                                  double.tryParse(addAmountController.text);
                              if (title.isEmpty || amount == null) return;

                              provider.addExpense(
                                Expense(
                                  id: provider.generateId(),
                                  title: title,
                                  amount: amount,
                                  category: selectedCategory,
                                  date: DateTime.now(),
                                ),
                              );

                              addTitleController.clear();
                              addAmountController.clear();
                              setState(() => isAddExpanded = false);
                            },
                            child: const Text("Save"),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: customBox(),
                      child: filtered.isEmpty
                          ? const Center(child: Text("No transactions found"))
                          : ListView.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) =>
                                  _transactionItem(filtered[index]),
                            ),
                    ),
                  ),
                ],
              ),
            ),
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
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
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
                child: const Text("Delete",
                    style: TextStyle(color: Colors.red)),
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
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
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