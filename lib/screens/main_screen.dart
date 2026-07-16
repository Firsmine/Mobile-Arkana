import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'tabs/home_tab.dart';
import 'tabs/bookmarks_tab.dart';
import 'tabs/worldbuilding_tab.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/profile_tab.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final isWriterOrAdmin = user != null && (user['role'] == 'writer' || user['role'] == 'admin');

    // Dynamically define tabs based on user role
    final List<Widget> tabs = [
      const HomeTab(),
      const BookmarksTab(),
      const WorldbuildingTab(),
      if (isWriterOrAdmin) const DashboardTab(),
      const ProfileTab(),
    ];

    final List<BottomNavigationBarItem> navItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.explore_outlined),
        activeIcon: Icon(Icons.explore),
        label: 'Explore',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.bookmark_outline),
        activeIcon: Icon(Icons.bookmark),
        label: 'Library',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.language_outlined),
        activeIcon: Icon(Icons.language),
        label: 'Worlds',
      ),
      if (isWriterOrAdmin)
        const BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_customize_outlined),
          activeIcon: Icon(Icons.dashboard_customize),
          label: 'Studio',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F15),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: tabs,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFF2E2E3E), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: const Color(0xFF13131A),
          selectedItemColor: const Color(0xFF8B5CF6),
          unselectedItemColor: const Color(0xFF9CA3AF),
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: navItems,
        ),
      ),
    );
  }
}
