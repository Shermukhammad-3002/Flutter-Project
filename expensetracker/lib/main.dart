import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'routes/app_routes.dart';
import 'providers/expense_provider.dart';
import 'models/expense.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(ExpenseAdapter());

  await Hive.openBox<Expense>('expenses');

  final provider = ExpenseProvider();
  await provider.init(); 
  await provider.loadRates(); 

  runApp(ExpenseTracker(provider: provider));
}

class ExpenseTracker extends StatelessWidget {
  final ExpenseProvider provider;

  const ExpenseTracker({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: provider, 
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expense Tracker',
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.green,
        ),
        initialRoute: AppRoutes.start,
        routes: AppRoutes.routes,
      ),
    );
  }
}