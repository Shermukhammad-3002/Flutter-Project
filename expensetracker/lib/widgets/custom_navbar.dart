import 'package:flutter/material.dart';
import '../widgets/currency_dialog.dart';
import '../routes/app_routes.dart';
import '../widgets/top_up_dialog.dart';

class CustomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.blue.shade50.withOpacity(0.8),
        border: Border.all(color: Colors.blueGrey),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(context, 'assets/images/homeicon.png', 0),
          _navItem(context, 'assets/images/transactionsicon.png', 1),
          _navItem(context, 'assets/images/Topupicon.png', 2),
          _navItem(context, 'assets/images/CurrencyIcon.png', 3),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, String path, int index) {
  bool isActive = currentIndex == index;

  return GestureDetector(
    onTap: () {
  if (index == 0 && currentIndex != 0) {
    Navigator.pushReplacementNamed(context, AppRoutes.home);

  } else if (index == 1 && currentIndex != 1) {
    Navigator.pushReplacementNamed(context, AppRoutes.transactions);

  } else if (index == 2) {
    // 💰 Top Up dialog
    showDialog(
      context: context,
      builder: (_) => const TopUpDialog(),
    );

  } else if (index == 3) {
    // 💱 Currency dialog
    showDialog(
      context: context,
      builder: (_) => const CurrencyDialog(),
    );
  }
},

    child: Opacity(
      opacity: isActive ? 1.0 : 0.5,
      child: Image.asset(
        path,
        height: isActive ? 42 : 34,
      ),
    ),
  );
}
}