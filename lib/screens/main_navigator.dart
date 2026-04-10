import 'package:flutter/material.dart';
import 'feed_screen.dart';
import 'marketplace_screen.dart';
import 'notes_list_screen.dart';
import 'profile_screen.dart';

class MainNavigator extends StatefulWidget {
  const MainNavigator({super.key});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;

  // The 4 Core Pillars of your Campus Ecosystem
  final List<Widget> _screens = [
    const FeedScreen(),        // Index 0: News & Community
    const NotesListScreen(),   // Index 1: The Treasure Trove
    const MarketplaceScreen(), // Index 2: Verified OLX
    const ProfileScreen(),     // Index 3: Student Hub
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack( // Using IndexedStack to keep scroll positions saved
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        elevation: 3,
        backgroundColor: Colors.white,
        indicatorColor: Colors.indigo[100],
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          // 1. Verified Feed
          NavigationDestination(
            icon: Icon(Icons.dynamic_feed_outlined), 
            selectedIcon: Icon(Icons.dynamic_feed, color: Colors.indigo),
            label: 'Feed',
          ),
          // 2. Academic Vault
          NavigationDestination(
            icon: Icon(Icons.auto_stories_outlined), 
            selectedIcon: Icon(Icons.auto_stories, color: Colors.indigo),
            label: 'Notes',
          ),
          // 3. Campus Marketplace
          NavigationDestination(
            icon: Icon(Icons.shopping_bag_outlined), 
            selectedIcon: Icon(Icons.shopping_bag, color: Colors.indigo),
            label: 'Market',
          ),
          // 4. Student Profile
          NavigationDestination(
            icon: Icon(Icons.person_outline), 
            selectedIcon: Icon(Icons.person, color: Colors.indigo),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}