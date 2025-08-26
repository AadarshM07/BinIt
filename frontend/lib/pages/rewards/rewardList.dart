import 'package:flutter/material.dart';
import 'package:frontend/pages/rewards/reward_card.dart';
import 'package:frontend/pages/rewards/reward_detail.dart';
import 'package:frontend/pages/rewards/rewards.dart';

// --- Rewards Section ---
class RewardsList extends StatelessWidget {
  RewardsList({super.key});

  void updatePoints(int newPoints) {}

  final List<Reward> allRewards = [
    Reward(
      code: "AMZ100GIFT2024",
      title: "Amazon Gift Card",
      description: "₹100 Amazon voucher for your purchases.",
      pointsRequired: 500,
      imageUrl: "https://img.icons8.com/color/96/amazon.png",
      detailedDescription:
          "Redeem this ₹100 Amazon gift card for millions of products including electronics, books, clothing, and more. Valid for 1 year from the date of issue.",
    ),
    Reward(
      code: "SBCOFFEE30DAYS",
      title: "Starbucks Coupon",
      description: "Get a free coffee at Starbucks.",
      pointsRequired: 300,
      imageUrl: "https://img.icons8.com/color/96/starbucks.png",
      detailedDescription:
          "Enjoy a complimentary handcrafted beverage of your choice at Starbucks. Valid within 30 days.",
    ),
    Reward(
      code: "SPOTIFY1MONTH",
      title: "Spotify Premium",
      description: "1 month of ad-free music.",
      pointsRequired: 700,
      imageUrl: "https://img.icons8.com/color/96/spotify.png",
      detailedDescription:
          "Ad-free streaming, unlimited skips, and offline downloads for 1 month.",
    ),
    Reward(
      code: "FLIP200SHOP",
      title: "Flipkart Gift Card",
      description: "₹200 Flipkart voucher for shopping.",
      pointsRequired: 600,
      imageUrl: "https://img.icons8.com/color/96/shopping-cart.png",
      detailedDescription:
          "Shop across millions of products with a ₹200 Flipkart voucher.",
    ),
    Reward(
      code: "NETFLIX1MONTH",
      title: "Netflix Premium",
      description: "1 month Netflix subscription.",
      pointsRequired: 800,
      imageUrl: "https://img.icons8.com/color/96/netflix.png",
      detailedDescription:
          "Unlimited movies, shows, and Netflix originals for 1 month.",
    ),
    Reward(
      code: "UBER50RIDE",
      title: "Uber Ride Credit",
      description: "₹50 credit for Uber rides.",
      pointsRequired: 250,
      imageUrl: "https://img.icons8.com/color/96/uber.png",
      detailedDescription:
          "₹50 ride credit, valid for 60 days on UberGo, UberX, and more.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Section Title ---
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Available Rewards",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          allRewards.isEmpty
              ? Container(
                  height: 100,
                  alignment: Alignment.center,
                  child: Text(
                    'No rewards available.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                )
              : SizedBox(
                  height: 225,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: allRewards.length,
                    itemBuilder: (context, index) {
                      final reward = allRewards[index];
                      return RewardCard(
                        reward: reward,
                        userPoints: 750,
                        onTap: () {
                          Navigator.push(
                            context,
                            PageRouteBuilder(
                              pageBuilder:
                                  (context, animation, secondaryAnimation) =>
                                      RewardDetailsPage(
                                        reward: reward,
                                        userPoints: 750,
                                        onClaimed: updatePoints,
                                      ),
                              transitionsBuilder:
                                  (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return SlideTransition(
                                      position: animation.drive(
                                        Tween(
                                          begin: const Offset(1.0, 0.0),
                                          end: Offset.zero,
                                        ).chain(
                                          CurveTween(curve: Curves.easeInOut),
                                        ),
                                      ),
                                      child: child,
                                    );
                                  },
                              transitionDuration: const Duration(
                                milliseconds: 300,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
