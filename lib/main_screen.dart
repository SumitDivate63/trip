import 'package:flutter/material.dart';
import 'images_screen.dart';
import 'videos_screen.dart';
import 'expenses_screen.dart';
import 'dart:ui';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    const ImagesScreenContent(), // Simplified versions for tab switching
    const VideosScreenContent(),
    const ExpensesScreenContent(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _pages[_currentIndex],
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Positioned(
      left: 20,
      right: 20,
      bottom: 24,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0x99201f1f),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.grid_view, Icons.grid_view_outlined),
                _buildNavItem(1, Icons.video_library, Icons.video_library_outlined),
                _buildNavItem(2, Icons.payments, Icons.payments_outlined),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: isSelected
            ? const BoxDecoration(color: Color(0xFF00f2ff), shape: BoxShape.circle)
            : null,
        child: Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isSelected ? const Color(0xFF00363a) : const Color(0xFFb9cacb),
        ),
      ),
    );
  }
}

// These would be the content of the screens without their own scaffold/bottom nav
class ImagesScreenContent extends StatelessWidget {
  const ImagesScreenContent({super.key});
  @override
  Widget build(BuildContext context) {
    return const ImagesScreen(); // For now just return the whole screen, but I should refactor to avoid nested scaffolds if possible.
  }
}

class VideosScreenContent extends StatelessWidget {
  const VideosScreenContent({super.key});
  @override
  Widget build(BuildContext context) {
    return const VideosScreen();
  }
}

class ExpensesScreenContent extends StatelessWidget {
  const ExpensesScreenContent({super.key});
  @override
  Widget build(BuildContext context) {
    return const ExpensesScreen();
  }
}
