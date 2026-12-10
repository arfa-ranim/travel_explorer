import 'package:flutter/material.dart';

import 'explore_screen.dart';
import 'my_trips_screen.dart';

// Holds the bottom bar. The selected tab is LOCAL state -> setState.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _screens = const [ExploreScreen(), MyTripsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.luggage), label: 'My Trips'),
        ],
      ),
    );
  }
}