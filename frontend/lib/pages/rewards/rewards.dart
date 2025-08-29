import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'reward_detail.dart';
import 'reward_card.dart';


class Reward {
  final String title;
  final String description;
  final int pointsRequired;
  final String imageUrl;
  final String code;
  final String? detailedDescription;
  
  Reward({
    required this.title,
    required this.description,
    required this.pointsRequired,
    required this.imageUrl,
    required this.code,
    this.detailedDescription,
  });
}


class RewardsPage extends StatefulWidget {
  final int userPoints;
  final Function(int) updateUserPoints;
  const RewardsPage({super.key,required this.updateUserPoints,required this.userPoints});
  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void updatePoints(int newPoints) {
    widget.updateUserPoints.call(newPoints);
    HapticFeedback.lightImpact();
  }

  // ✅ Rewards Data
  final List<Reward> rewards = [
    Reward(
      code: "AMZ100GIFT2024",
      title: "Amazon Gift Card",
      description: "₹100 Amazon voucher for your purchases.",
      pointsRequired: 500,
      imageUrl: "https://img.icons8.com/color/96/amazon.png",
      detailedDescription: "Redeem this ₹100 Amazon gift card for millions of products including electronics, books, clothing, and more. Valid for 1 year from the date of issue.",
    ),
    Reward(
      code: "SBCOFFEE30DAYS",
      title: "Starbucks Coupon",
      description: "Get a free coffee at Starbucks.",
      pointsRequired: 300,
      imageUrl: "https://img.icons8.com/color/96/starbucks.png",
      detailedDescription: "Enjoy a complimentary handcrafted beverage of your choice at Starbucks. Valid within 30 days.",
    ),
    Reward(
      code: "SPOTIFY1MONTH",
      title: "Spotify Premium",
      description: "1 month of ad-free music.",
      pointsRequired: 700,
      imageUrl: "https://img.icons8.com/color/96/spotify.png",
      detailedDescription: "Ad-free streaming, unlimited skips, and offline downloads for 1 month.",
    ),
    Reward(
      code: "FLIP200SHOP",
      title: "Flipkart Gift Card",
      description: "₹200 Flipkart voucher for shopping.",
      pointsRequired: 600,
      imageUrl: "https://img.icons8.com/color/96/shopping-cart.png",
      detailedDescription: "Shop across millions of products with a ₹200 Flipkart voucher.",
    ),
    Reward(
      code: "NETFLIX1MONTH",
      title: "Netflix Premium",
      description: "1 month Netflix subscription.",
      pointsRequired: 800,
      imageUrl: "https://img.icons8.com/color/96/netflix.png",
      detailedDescription: "Unlimited movies, shows, and Netflix originals for 1 month.",
    ),
    Reward(
      code: "UBER50RIDE",
      title: "Uber Ride Credit",
      description: "₹50 credit for Uber rides.",
      pointsRequired: 250,
      imageUrl: "https://img.icons8.com/color/96/uber.png",
      detailedDescription: "₹50 ride credit, valid for 60 days on UberGo, UberX, and more.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: Image.asset("assets/icons/BinIt.png"),
        title: const Text(
          "Rewards Store",
          style: TextStyle(fontWeight: FontWeight.w500),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("Points refresh coming soon!"),
                  backgroundColor: Colors.blue[600],
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  margin: const EdgeInsets.all(16),
                ),
              );
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // --- Header with Points ---
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green[400]!, Colors.green[600]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.stars,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Your Points Balance",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.userPoints.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            "Keep earning to unlock more rewards!",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Section Header ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(
                  children: [
                    const Text(
                      "Available Rewards",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      "${rewards.length} items",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Rewards Grid ---
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final reward = rewards[index];
                    return RewardCard(
                      reward: reward,
                      userPoints: widget.userPoints,
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                RewardDetailsPage(
                                  reward: reward,
                                  userPoints: widget.userPoints,
                                  onClaimed: updatePoints,
                                ),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return SlideTransition(
                                position: animation.drive(
                                  Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                                      .chain(CurveTween(curve: Curves.easeInOut)),
                                ),
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 300),
                          ),
                        );
                      },
                    );
                  },
                  childCount: rewards.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}
