import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/upcoming_Events.dart';
import 'package:frontend/pages/campaign/view_details.dart';
// this imports EventBase, NearbyEvent, UpcomingEvent

class EventCard extends StatelessWidget {
  final EventBase event;

  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top image/placeholder
          Container(
            height: 90,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Center(
              child: Icon(Icons.event, size: 36, color: Colors.grey[400]),
            ),
          ),

          // Event details + button
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      event.date,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      event.time,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                  ],
                ),
                if (event.volunteerCount != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${event.volunteerCount} volunteers',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
                if (event.distance != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    event.distance!,
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 34,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        PageRouteBuilder(
                          transitionDuration: const Duration(milliseconds: 700),
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  EventDetailsPage(event: event),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                                // Springy slide-in from the right
                                final curvedAnimation = CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.fastEaseInToSlowEaseOut,
                                );

                                final offsetAnimation = Tween<Offset>(
                                  begin: const Offset(
                                    1.0,
                                    0.0,
                                  ), // start fully offscreen right
                                  end: Offset.zero, // end at normal position
                                ).animate(curvedAnimation);

                                return SlideTransition(
                                  position: offsetAnimation,
                                  child: child,
                                );
                              },
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      event.isActive ? 'Join Now!' : 'View Details',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
