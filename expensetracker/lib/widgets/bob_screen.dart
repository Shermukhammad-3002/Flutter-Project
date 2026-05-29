import 'package:flutter/material.dart';
import '../providers/expense_provider.dart';

class BobScreen extends StatefulWidget {
  final BobMood mood;

  const BobScreen({super.key, required this.mood});

  @override
  State<BobScreen> createState() => _BobScreenState();
}

class _BobScreenState extends State<BobScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<Offset> _animation;

  late String message;
  late String imagePath;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: const Offset(0, 0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    switch (widget.mood) {
      case BobMood.happy:
        message = "That's my man. Thanks for the money, King";
        imagePath = "assets/images/bob_happy.png";
        break;

      case BobMood.proud:
        message = "You have been managing your budget well. Keep up the good work, King!";
        imagePath = "assets/images/bob_proud.png";
        break;

      case BobMood.warning:
        message = "It hasn’t even been two weeks and you have already spent more than half of your budget for the month. Watch yourself... I am warning you...";
        imagePath = "assets/images/bob_warning.png";
        break;

      case BobMood.broke:
        message = "Maaan, what did I tell you about watching for yourself... You exceeded your limit for the month... Now I am broke ";
        imagePath = "assets/images/bob_broke.png";
        break;

      case BobMood.none:
        message = "";
        imagePath = "";
        break;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Stack(
        children: [
          // 🔹 Dark overlay only
          Container(
            color: Colors.black.withOpacity(0.5),
          ),

          Positioned(
            top: 120,
            left: 20,
            right: MediaQuery.of(context).size.width * 0.35,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black, // ✅ FIX: no more orange
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            right: -20,
            child: SlideTransition(
              position: _animation,
              child: Image.asset(
                imagePath,
                height: MediaQuery.of(context).size.height * 0.6,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}