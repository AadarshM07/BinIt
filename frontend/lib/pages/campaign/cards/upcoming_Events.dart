import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/EventCard.dart';
import 'package:frontend/pages/campaign/event_list.dart';

// ✅ Single Event Model
class Event {
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String volunteerCount; // applicable for upcoming
  final double distance; // in km, applicable for nearby
  final bool isActive; // applicable for upcoming

  Event({
    required this.description,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.volunteerCount,
    required this.distance,
    required this.isActive,
  });
}

// --- Main Events Section (Upcoming or Nearby) ---
class Events extends StatelessWidget {
  final String type; // "upcoming" or "nearby"
  Events({super.key, required this.type});

  // ✅ Unified event list
  final List<Event> allEvents = [
    Event(
      title: 'Recycling Drive',
      description: "Collect and recycle plastic waste in your community.",
      startDate: DateTime(2025, 8, 25, 11, 0),
      endDate: DateTime(2025, 8, 25, 13, 0),
      volunteerCount: '100+',
      distance: 1.2,
      isActive: false,
    ),
    Event(
      title: 'Tree Planting',
      description: "Join us in planting trees for a greener tomorrow.",
      startDate: DateTime(2025, 8, 26, 9, 0),
      endDate: DateTime(2025, 8, 26, 12, 0),
      volunteerCount: '150+',
      distance: 3.5,
      isActive: true,
    ),
    Event(
      title: 'Lake Cleanup',
      description: "Help restore our local lakes by removing plastic waste.",
      startDate: DateTime(2025, 8, 27, 14, 0),
      endDate: DateTime(2025, 8, 27, 17, 0),
      volunteerCount: '200+',
      distance: 5.0,
      isActive: false,
    ),
    Event(
      title: 'Community Garden',
      description: "Work together to maintain the community garden.",
      startDate: DateTime(2025, 8, 28, 9, 0),
      endDate: DateTime(2025, 8, 28, 12, 0),
      volunteerCount: '50+',
      distance: 1.2,
      isActive: true,
    ),
    Event(
      title: 'River Monitoring',
      description: "Track and record pollution levels in the river.",
      startDate: DateTime(2025, 9, 5, 8, 0),
      endDate: DateTime(2025, 9, 5, 11, 0),
      volunteerCount: '30+',
      distance: 2.0,
      isActive: false,
    ),
    Event(
      title: 'Local Park Cleanup',
      description: "Remove garbage and plastics from the city park.",
      startDate: DateTime(2025, 9, 12, 10, 0),
      endDate: DateTime(2025, 9, 12, 14, 0),
      volunteerCount: '120+',
      distance: 1.5,
      isActive: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _buildEventsSection(context);
  }

  Widget _buildEventsSection(BuildContext context) {
    // ✅ Filter logic
    List<Event> events = allEvents.where((event) {
      if (type == "upcoming") return true;
      if (type == "nearby") return true;
      return false;
    }).toList();

    // ✅ Sort
    if (type == "upcoming") {
      events.sort((a, b) => a.startDate.compareTo(b.startDate));
    } else {
      events.sort((a, b) => a.distance.compareTo(b.distance));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Section Title ---
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              type == "upcoming" ? 'Upcoming Events' : 'Nearby Events',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EventsListPage(
                      title: type == "upcoming" ? 'Upcoming Events' : 'Nearby Events',
                      events: events,
                      type: type,
                    ),
                  ),
                );
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // --- Events List / Empty ---
        events.isEmpty
            ? Container(
                height: 100,
                alignment: Alignment.center,
                child: Text(
                  'No $type events found.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              )
            : SizedBox(
                height: 255,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: events.length,
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return EventCard(event: event, type: type);
                  },
                ),
              ),
      ],
    );
  }
}
