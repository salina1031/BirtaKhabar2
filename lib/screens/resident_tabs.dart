import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'alerts_screen.dart';
import 'business_screen.dart';
import 'profile_screen.dart';
import 'tip_submit_screen.dart';

class ResidentTabs extends StatefulWidget {
  const ResidentTabs({super.key});

  @override
  State<ResidentTabs> createState() => _ResidentTabsState();
}

class _ResidentTabsState extends State<ResidentTabs> {
  int _index = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(onOpenAlerts: () => setState(() => _index = 1)),
      const AlertsScreen(),
      const BusinessScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TipSubmitScreen()),
                );
              },
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Submit Tip'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.warning_amber_outlined),
            selectedIcon: Icon(Icons.warning_amber),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Business',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}