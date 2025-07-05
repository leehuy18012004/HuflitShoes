import 'package:flutter/material.dart';
import '../screens/home_screen.dart';

class OnboardingPage extends StatelessWidget {
  final String title;
  final String imagePath;
  final bool isFirst;
  final bool isLast;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.imagePath,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          if (title.isNotEmpty)
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          Image.asset(imagePath, height: 450),
          const SizedBox(height: 20),
          isLast
              ? GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
                child: Container(
                  height: 50,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'Mua ngay',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              )
              : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
