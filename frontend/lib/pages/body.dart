import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/events.dart';
import 'package:frontend/pages/leaderboardPage.dart';
import 'package:frontend/pages/profile/profile.dart';
import 'package:frontend/pages/rewards/rewards.dart';
import 'package:frontend/pages/map/map_page.dart';


// --- Main App Shell with Bottom Navigation ---
class Campaigns extends StatefulWidget {
  const Campaigns({super.key});

  @override
  State<Campaigns> createState() => _CampaignsState();
}



class _CampaignsState extends State<Campaigns> {
  int _selectedIndex = 0;

  final User _user = User(
    name: "Rohith K Pradeep",
    username: "pinjinx",
    email: "r@gmail.com",
    phone: "123456789",
    events: 8,
    points: 465,
    rank: "#114",
    profileImage: "https://i.pravatar.cc/150?img=3", // dummy pic
  );

  int userPoints = 750;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  int updateUserPoints(int val){
    setState(() {
      userPoints = val;
    });
    return userPoints;
  }




  @override
  Widget build(BuildContext context) {
    // ✅ Must be inside build so it can use `_user`
    final List<Widget> widgetOptions = <Widget>[
      MapPage(),
      EventsPage(userPoints: userPoints,),
      const LeaderboardPage(),
      RewardsPage(userPoints: userPoints,updateUserPoints: updateUserPoints,),
      ProfilePage(user: _user),
    ];

    return Scaffold(
      body: Center(child: widgetOptions[_selectedIndex]),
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
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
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
