import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;
  late Timer _timer;

  final List<Map<String, String>> _pages = [
    {
      "image": "assets/images/wl1.png",
      "title": "Chất lượng bắt đầu từ bước chân!",
    },
    {
      "image": "assets/images/wl2.png",
      "title": "Giày không chỉ để đi – mà để khẳng định cá tính!",
    },
    {
      "image": "assets/images/wl3.png",
      "title": "Giày đẹp không chờ đợi – mua ngay thôi kẻo lỡ!",
    },
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (Timer timer) {
      if (_currentPage < 2) {
        _currentPage++;
        _controller.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      } else {
        // Dừng Timer khi đến trang cuối
        _timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _controller,
        itemCount: _pages.length,
        itemBuilder: (context, index) {
          return OnboardingPage(
            title: _pages[index]['title']!,
            imagePath: _pages[index]['image']!,
            isFirst: index == 0,
            isLast: index == _pages.length - 1,
          );
        },
      ),
    );
  }
}
