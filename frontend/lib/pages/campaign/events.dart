import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/majorEvents.dart';
import 'dart:async';
import 'package:frontend/pages/campaign/cards/EventBuilder.dart';
import 'package:frontend/pages/campaign/grid_viewer.dart';
import 'package:frontend/pages/campaign/quiz/quizBuilder.dart';
import 'package:frontend/pages/rewards/rewardList.dart';



class EventsPage extends StatefulWidget {
  final int userPoints;
  const EventsPage({super.key,required this.userPoints});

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
      imageGradient: [Colors.green, Colors.green.shade700],
    ),
    MajorEvent(
      title: 'Beach Cleanup Drive',
      description:
          'Help clean our beautiful beaches and protect marine life from pollution.',
      location: 'Mumbai',
      participantCount: '750+',
      imageGradient: [Colors.blue, Colors.blue.shade700],
    ),
    MajorEvent(
      title: 'Forest Conservation',
      description:
          'Participate in tree planting and forest conservation activities.',
      location: 'Bangalore',
      participantCount: '300+',
      imageGradient: [Colors.teal, Colors.teal.shade700],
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
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: RewardsList(),
                        ),
                        const SizedBox(height: 32),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Quizzes(),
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
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                alignment: WrapAlignment.end,
                children: [
                  _buildStatChip(Icons.stars, widget.userPoints.toString()),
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
        color: Colors.green,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
