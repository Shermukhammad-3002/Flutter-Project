import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/expense.dart';
import '../services/exchange_service.dart';

enum BobMood { happy, proud, warning, broke, none }

class BobDecision {
  final bool shouldShow;
  final BobMood mood;

  BobDecision(this.shouldShow, this.mood);
}

class ExpenseProvider extends ChangeNotifier {

  // hive box
  late Box<Expense> _box;
  bool _isInitialized = false;

  Future<void> init() async {
    try {
      _box = Hive.box<Expense>('expenses');
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint("Hive init error: $e");
    }
  }

  List<Expense> get expenses {
    if (!_isInitialized) return [];
    final list = _box.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  String generateId() => DateTime.now().microsecondsSinceEpoch.toString();

  // currency conversion
  Map<String, double> _rates = {};
  String _currency = "USD";

  Map<String, double> get rates => _rates;
  String get currency => _currency;

  Future<void> loadRates() async {
    try {
      _rates = await ExchangeService.fetchRates();
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading rates: $e");
    }
  }

  void setCurrency(String newCurrency) {
    _currency = newCurrency;
    notifyListeners();
  }

  double convert(double amount) {
    if (_currency == "USD") return amount;
    final rate = _rates[_currency];
    if (rate == null) return amount;
    return amount * rate;
  }

  String get currencySymbol {
    switch (_currency) {
      case "UZS": return "so'm ";
      case "EUR": return "€";
      case "GBP": return "£";
      case "CNY": return "¥";
      default:    return "\$";
    }
  }

  String format(double amount) {
    final converted = convert(amount);
    final isNegative = converted < 0;
    final value = converted.abs();

    final parts = value.toStringAsFixed(2).split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];

    final buffer = StringBuffer();
    for (int i = 0; i < integerPart.length; i++) {
      final positionFromEnd = integerPart.length - i;
      buffer.write(integerPart[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(' ');
      }
    }

    return "${isNegative ? '-' : ''}$currencySymbol${buffer.toString()}.$decimalPart";
  }

  
  double _initialBudget = 2000;
  double get initialBudget => _initialBudget;

  double get totalSpent =>
      expenses.where((e) => e.amount > 0).fold(0, (sum, e) => sum + e.amount);

  double get totalTopUps =>
      expenses.where((e) => e.amount < 0).fold(0, (sum, e) => sum + e.amount.abs());

  double get remaining => _initialBudget - totalSpent + totalTopUps;

  double get remainingPercent =>
      _initialBudget == 0 ? 0 : remaining / _initialBudget;

  int _currentMonth = DateTime.now().month;
  DateTime? _lastBobShown;

  // adding an expense
  BobDecision addExpense(Expense expense) {
    _checkNewMonth();
    _box.put(expense.id, expense);
    notifyListeners();
    return _evaluateBob();
  }

  // deleting an expense
  void deleteExpense(String id) {
    _box.delete(id);
    notifyListeners();
  }

  // updating an expense
  void updateExpense(String id, Expense updated) {
    _box.put(id, updated);
    notifyListeners();
  }

  // Bob's decision logic
  BobDecision _evaluateBob() {
    final now = DateTime.now();

    if (remaining <= 0) {
      return _canShowBob()
          ? BobDecision(true, BobMood.broke)
          : BobDecision(false, BobMood.none);
    }

    if (now.day < 20 && totalSpent > _initialBudget * 0.5) {
      return _canShowBob()
          ? BobDecision(true, BobMood.warning)
          : BobDecision(false, BobMood.none);
    }

    if (now.day >= 20 && remainingPercent >= 0.7) {
      return _canShowBob()
          ? BobDecision(true, BobMood.proud)
          : BobDecision(false, BobMood.none);
    }

    return BobDecision(false, BobMood.none);
  }

  bool _canShowBob() {
    final now = DateTime.now();
    if (_lastBobShown != null &&
        now.difference(_lastBobShown!).inMinutes < 30) {
      return false;
    }
    _lastBobShown = now;
    return true;
  }

  void _checkNewMonth() {
    final now = DateTime.now();
    if (now.month != _currentMonth) {
      _currentMonth = now.month;
    }
  }
}