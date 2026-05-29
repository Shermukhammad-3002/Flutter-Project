import 'package:flutter/material.dart';
import '../screens/start_screen.dart';
import '../screens/intro_screen.dart';
import '../screens/home_screen.dart';
import '../screens/transaction_history_screen.dart';

class AppRoutes {
  static const String start = '/';
  static const String intro = '/intro';
  static const String home = '/home';
  static const String transactions = '/transactions';

  static final Map<String, WidgetBuilder> routes = {
    start: (context) => const StartScreen(),
    intro: (context) => const IntroScreen(),
    home: (context) => const HomeScreen(),
    transactions: (context) => const TransactionHistoryScreen(),
  };
}