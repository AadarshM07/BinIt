import 'package:flutter/material.dart';
import './campaign/events.dart'; 
import './create/create_content_page.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Organization Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const OrganizationLoginWrapper(),
    );
  }
}

// This wrapper handles the login and then shows the main page
class OrganizationLoginWrapper extends StatelessWidget {
  const OrganizationLoginWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // For demo purposes, we'll directly show the main page
    // In a real app, you'd check login status first
    return OrganizationMainPage(
      organizationName: "Eco Warriors",
      organizationId: "org_123",
    );
  }
}

class OrganizationMainPage extends StatefulWidget {
  final String organizationName;
  final String organizationId;

  const OrganizationMainPage({
    super.key,
    required this.organizationName,
    required this.organizationId,
  });

  @override
  State<OrganizationMainPage> createState() => _OrganizationMainPageState();
}

class _OrganizationMainPageState extends State<OrganizationMainPage> {
  int _selectedIndex = 0;

  // Pages for the bottom navigation
  static final List<Widget> _pages = [
    const EventsPage(), // Events page
    const PlaceholderWidget(title: "Map - Coming Soon"), // Map page
    const PlaceholderWidget(title: "Create Event - Coming Soon"), // Create Event page
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Bottom navigation bar
  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey[600],
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.event_outlined),
            activeIcon: Icon(Icons.event),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle),
            label: 'Create',
          ),
        ],
      ),
    );
  }

  // Add this method for routing to create page
 void _navigateToCreate() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => CreateContentPage(
        organizationName: widget.organizationName,
        organizationId: widget.organizationId,
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.organizationName),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          if (_selectedIndex == 0) // Only show map icon on Events page
            IconButton(
              icon: const Icon(Icons.map_outlined),
              onPressed: () {
                // Navigate to map view
                setState(() {
                  _selectedIndex = 1; // Switch to Map tab
                });
              },
            ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: _buildBottomNavigation(),
      // Add floating action button for create functionality
     floatingActionButton: _selectedIndex == 2
    ? FloatingActionButton(
        onPressed: _navigateToCreate,
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      )
    : null,

    );
  }
}

// Placeholder widget for pages that aren't implemented yet
class PlaceholderWidget extends StatelessWidget {
  final String title;

  const PlaceholderWidget({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.build,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}