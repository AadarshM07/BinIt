import 'package:flutter/material.dart';

class LeaderboardPage extends StatefulWidget {
  const LeaderboardPage({super.key});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  int _selectedTimeFilter = 2; // 0: Today, 1: Week, 2: Month, 3: All Time
  int _selectedNavIndex = 1; // 1 for Leaderboard (current page)

  // Mock data for different time filters
  final List<Map<String, dynamic>> _topUsersMonthly = [
    {'name': 'Alex J.', 'points': '5,420', 'avatar': '👤', 'rank': 1},
    {'name': 'Sarah M.', 'points': '4,820', 'avatar': '👤', 'rank': 2},
    {'name': 'Mike T.', 'points': '4,550', 'avatar': '👤', 'rank': 3},
  ];

  final List<Map<String, dynamic>> _topUsersWeekly = [
    {'name': 'Emma W.', 'points': '2,150', 'avatar': '👤', 'rank': 1},
    {'name': 'Alex J.', 'points': '1,980', 'avatar': '👤', 'rank': 2},
    {'name': 'John D.', 'points': '1,750', 'avatar': '👤', 'rank': 3},
  ];

  final List<Map<String, dynamic>> _topUsersToday = [
    {'name': 'Mike T.', 'points': '850', 'avatar': '👤', 'rank': 1},
    {'name': 'Sarah M.', 'points': '720', 'avatar': '👤', 'rank': 2},
    {'name': 'Alex J.', 'points': '680', 'avatar': '👤', 'rank': 3},
  ];

  final List<Map<String, dynamic>> _topUsersAllTime = [
    {'name': 'Alex J.', 'points': '25,420', 'avatar': '👤', 'rank': 1},
    {'name': 'Sarah M.', 'points': '22,150', 'avatar': '👤', 'rank': 2},
    {'name': 'Emma W.', 'points': '19,870', 'avatar': '👤', 'rank': 3},
  ];

  List<Map<String, dynamic>> get _currentTopUsers {
    switch (_selectedTimeFilter) {
      case 0:
        return _topUsersToday;
      case 1:
        return _topUsersWeekly;
      case 2:
        return _topUsersMonthly;
      case 3:
        return _topUsersAllTime;
      default:
        return _topUsersMonthly;
    }
  }

  List<Map<String, dynamic>> get _currentListItems {
    switch (_selectedTimeFilter) {
      case 0:
        return List.generate(
            15,
            (index) => {
                  'rank': index + 4,
                  'name': 'User ${index + 1}',
                  'points': '${(15 - index) * 50}',
                  'avatar': '👤'
                });
      case 1:
        return List.generate(
            15,
            (index) => {
                  'rank': index + 4,
                  'name': 'User ${index + 1}',
                  'points': '${(15 - index) * 120}',
                  'avatar': '👤'
                });
      case 2:
        return List.generate(
            15,
            (index) => {
                  'rank': index + 4,
                  'name': 'User ${index + 1}',
                  'points': '${(15 - index) * 300}',
                  'avatar': '👤'
                });
      case 3:
        return List.generate(
            15,
            (index) => {
                  'rank': index + 4,
                  'name': 'User ${index + 1}',
                  'points': '${(15 - index) * 1500}',
                  'avatar': '👤'
                });
      default:
        return List.generate(
            15,
            (index) => {
                  'rank': index + 4,
                  'name': 'User ${index + 1}',
                  'points': '${(15 - index) * 300}',
                  'avatar': '👤'
                });
    }
  }

  void _onTimeFilterSelected(int index) {
    setState(() {
      _selectedTimeFilter = index;
    });
  }

  void _onNavItemSelected(int index) {
    if (index == _selectedNavIndex) return;

    setState(() {
      _selectedNavIndex = index;
    });

    // Navigation 
    switch (index) {
      case 0:
        // Maps page
        print("Navigate to Maps page");
        break;
      case 1:
        // Leaderboard page (current)
        print("Already on Leaderboard page");
        break;
      case 2:
        // Rewards page
        print("Navigate to Rewards page");
        break;
      case 3:
        // Profile page
        print("Navigate to Profile page");
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Leaderboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Time filter chips
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTimeChip('Today', 0),
                _buildTimeChip('Week', 1),
                _buildTimeChip('Month', 2),
                _buildTimeChip('All Time', 3),
              ],
            ),
          ),

          // Top 3 users with crowns
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Second place
                _buildTopUser(
                  name: _currentTopUsers[1]['name'],
                  points: _currentTopUsers[1]['points'],
                  rank: _currentTopUsers[1]['rank'],
                  avatar: _currentTopUsers[1]['avatar'],
                ),

                // First place
                _buildTopUser(
                  name: _currentTopUsers[0]['name'],
                  points: _currentTopUsers[0]['points'],
                  rank: _currentTopUsers[0]['rank'],
                  avatar: _currentTopUsers[0]['avatar'],
                  isFirst: true,
                ),

                // Third place
                _buildTopUser(
                  name: _currentTopUsers[2]['name'],
                  points: _currentTopUsers[2]['points'],
                  rank: _currentTopUsers[2]['rank'],
                  avatar: _currentTopUsers[2]['avatar'],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Leaderboard list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _currentListItems.length,
              itemBuilder: (context, index) {
                final item = _currentListItems[index];
                return _buildLeaderboardItem(
                  rank: item['rank'],
                  name: item['name'],
                  points: item['points'],
                  avatar: item['avatar'],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeChip(String text, int index) {
    final isSelected = _selectedTimeFilter == index;
    return GestureDetector(
      onTap: () => _onTimeFilterSelected(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E8) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: const Color(0xFF4CAF50), width: 1.5)
              : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected ? const Color(0xFF4CAF50) : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildTopUser({
    required String name,
    required String points,
    required int rank,
    required String avatar,
    bool isFirst = false,
  }) {
    return Column(
      children: [
        // Crown for first place
        if (isFirst)
          const Icon(Icons.emoji_events, color: Color(0xFFFFD700), size: 32),

        if (isFirst) const SizedBox(height: 8),

        // Avatar
        Container(
          width: isFirst ? 80 : 60,
          height: isFirst ? 80 : 60,
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E8),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFF4CAF50),
              width: isFirst ? 3 : 2,
            ),
          ),
          child: Center(
            child: Text(
              avatar,
              style: TextStyle(fontSize: isFirst ? 32 : 24),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // Name
        Text(
          name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isFirst ? 16 : 14,
          ),
        ),

        const SizedBox(height: 4),

        // Points
        Text(
          '$points pts',
          style: TextStyle(
            color: const Color(0xFF4CAF50),
            fontWeight: FontWeight.bold,
            fontSize: isFirst ? 16 : 14,
          ),
        ),

        const SizedBox(height: 8),

        // Rank circle
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Color(0xFF4CAF50),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$rank',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem({
    required int rank,
    required String name,
    required String points,
    required String avatar,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rank
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E8),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4CAF50),
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Avatar
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E8),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                avatar,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Name
          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Points
          Text(
            '$points pts',
            style: const TextStyle(
              color: Color(0xFF4CAF50),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  
}