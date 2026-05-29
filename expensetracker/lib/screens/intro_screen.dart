import 'package:flutter/material.dart';
import '../routes/app_routes.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<Offset> _animation;

  final String message = """Hi! I am Bob!

    I am you but in the app. Your money is my money, so spend it wisely.
    Watch yourself, King!""";

  @override
  void initState() {
    super.initState();
  
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _animation = Tween<Offset>(
      begin: const Offset(0, 1), 
      end: const Offset(0, 0),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

 @override
Widget build(BuildContext context) {
  return Scaffold(
    body: GestureDetector(
      onTap: () {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      },
      child: Stack(
        children: [
          // 🔹 Background
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/start_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 🔹 Dark overlay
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
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            right: -20, 
            child: SlideTransition(
              position: _animation,
              child: Image.asset(
                'assets/images/bob.png',
                height: MediaQuery.of(context).size.height * 0.6, 
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}