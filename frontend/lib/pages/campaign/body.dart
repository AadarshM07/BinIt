import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/upcoming_Events.dart';
import 'package:frontend/pages/campaign/cards/majorEvents.dart';
import 'package:frontend/pages/campaign/grid_viewer.dart';

import 'package:frontend/pages/leaderboardPage.dart';
import 'package:frontend/pages/profile.dart';
import 'package:frontend/pages/rewards/rewardList.dart';
import 'dart:async';
import 'package:frontend/pages/rewards/rewards.dart';

// --- Main App Shell with Bottom Navigation ---
class Campaigns extends StatefulWidget {
  const Campaigns({super.key});

  @override
  State<Campaigns> createState() => _CampaignsState();
}

class _CampaignsState extends State<Campaigns> {
  int _selectedIndex = 0;

  // --- NEW: List of pages for the Bottom Navigation Bar ---
  static final List<Widget> _widgetOptions = <Widget>[
    const EventsPage(), // The main page with all the events
    const LeaderboardPage(), // Placeholder page
    RewardsPage(), // Placeholder page
    const ProfilePage(), // Placeholder page
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: _widgetOptions.elementAt(_selectedIndex)),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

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
            icon: Icon(Icons.event_note_outlined),
            activeIcon: Icon(Icons.event_note),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_outlined),
            activeIcon: Icon(Icons.leaderboard),
            label: 'Leaderboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.flash_on_outlined),
            activeIcon: Icon(Icons.flash_on),
            label: 'Rewards',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// --- Main Events Page (Previously the entire screen) ---
class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String _searchQuery = "";
  late PageController _majorEventsPageController;
  late Timer _autoScrollTimer;
  int _currentMajorEventIndex = 0;

  // Event data models
  final List<MajorEvent> majorEvents = [
    MajorEvent(
      title: 'Yamuna Clean Drive',
      description:
          'Join together in saving our planet by organizing and participating in local clean drive.',
      location: 'Delhi',
      participantCount: '500+',
      imageGradient: [Colors.green[300]!, Colors.green[600]!],
    ),
    MajorEvent(
      title: 'Beach Cleanup Drive',
      description:
          'Help clean our beautiful beaches and protect marine life from pollution.',
      location: 'Mumbai',
      participantCount: '750+',
      imageGradient: [Colors.blue[300]!, Colors.blue[600]!],
    ),
    MajorEvent(
      title: 'Forest Conservation',
      description:
          'Participate in tree planting and forest conservation activities.',
      location: 'Bangalore',
      participantCount: '300+',
      imageGradient: [Colors.teal[300]!, Colors.teal[600]!],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _majorEventsPageController = PageController();
    _startAutoScroll();
    _animationController.forward();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted || !_majorEventsPageController.hasClients) return;
      _currentMajorEventIndex =
          (_currentMajorEventIndex + 1) % majorEvents.length;
      _majorEventsPageController.animateToPage(
        _currentMajorEventIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  void _navigateToMajorEvent(int index) {
    _currentMajorEventIndex = index;
    _majorEventsPageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() {});
  }

  @override
  void dispose() {
    _animationController.dispose();
    _majorEventsPageController.dispose();
    _autoScrollTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: MajorEventsSection(
                          majorEvents: majorEvents,
                          currentIndex: _currentMajorEventIndex,
                          pageController: _majorEventsPageController,
                          onNavigate: _navigateToMajorEvent,
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (_searchQuery.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: EventsGrid(searchQuery: _searchQuery),
                        )
                      else ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Events(type: "upcoming"),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: RewardsList(),
                        ),
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Events(type: "nearby"),
                        ),
                      ],

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset("assets/icons/BinIt.png", width: 50, height: 50),
              const Text(
                'BINIT',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              // --- FIX: Using Wrap to prevent overflow on small screens ---
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                alignment: WrapAlignment.end,
                children: [
                  _buildStatChip(Icons.delete_outline, '8'),
                  _buildStatChip(Icons.stars, '#3102'),
                  _buildStatChip(Icons.trending_up, '1233'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey[500]),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search Events',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.trim().toLowerCase();
                      });
                    },
                  ),
                ),
                Icon(Icons.tune, color: Colors.grey[500]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
