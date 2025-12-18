import 'package:flutter/material.dart';
import '../../marketplace/presentation/marketplace_screen.dart';
import '../../marketplace/presentation/add_product_screen.dart';
import '../../chat/presentation/messages_screen.dart';
import 'widgets/custom_bottom_nav.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Pages
  final List<Widget> _pages = [
    const MarketplaceScreen(),
    const _PlaceholderScreen(title: "Keşfet", icon: Icons.search),
    const _PlaceholderScreen(
      title: "İlan Ekle",
      icon: Icons.add_circle_outline,
    ), // Usually a modal
    const MessagesScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      // Show upload modal
      _showUploadModal();
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _showUploadModal() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddProductScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Important for glassmorphism nav
      body: Stack(
        children: [
          // Main Content
          IndexedStack(index: _selectedIndex, children: _pages),

          // Custom Floating Navigation
          CustomBottomNav(
            selectedIndex: _selectedIndex,
            onItemSelected: _onItemTapped,
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PlaceholderScreen({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF9F9F9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
