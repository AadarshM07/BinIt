import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/pages/rewards/rewards.dart';

class RewardCard extends StatelessWidget {
  final Reward reward;
  final int userPoints;
  final Function() onTap;

  const RewardCard({
    super.key,
    required this.reward,
    required this.userPoints,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final canRedeem = userPoints >= reward.pointsRequired;
    final pointsShort = reward.pointsRequired - userPoints;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 180, // ✅ fixed width for horizontal scroll
        margin: const EdgeInsets.only(right: 12), // spacing between cards
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: canRedeem ? Colors.green[200]! : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Image Section ---
            SizedBox(
              height: 100, // ✅ fixed height
              child: Center(
                child: Stack(
                  children: [
                    Image.network(
                      reward.imageUrl,
                      height: 60,
                      width: 60,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.card_giftcard,
                          size: 60,
                          color: Colors.grey[400],
                        );
                      },
                    ),
                    if (!canRedeem)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.lock,
                            color: Colors.grey,
                            size: 24,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // --- Content Section ---
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reward.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: canRedeem ? Colors.black87 : Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reward.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Points Section
                  Row(
                    children: [
                      Icon(
                        Icons.stars,
                        size: 16,
                        color: canRedeem ? Colors.orange : Colors.grey[400],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${reward.pointsRequired}",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: canRedeem ? Colors.orange : Colors.grey[400],
                        ),
                      ),
                      const Spacer(),
                      if (!canRedeem)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "+$pointsShort",
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.red[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // --- Status Bar ---
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: canRedeem ? Colors.green[500] : Colors.grey[300],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
