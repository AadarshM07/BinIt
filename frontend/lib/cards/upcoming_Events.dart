import 'package:flutter/material.dart';

// Common event interface
abstract class EventBase {
  String get title;
  String get date;
  String get time;
  String? get volunteerCount; // only for upcoming events
  String? get distance; // only for nearby events
  bool get isActive; // only for upcoming events
}

// UpcomingEvent model
class UpcomingEvent implements EventBase {
  @override
  final String title;
  @override
  final String time;
  @override
  final String date;
  @override
  final String volunteerCount;
  @override
  final bool isActive;

  @override
  String? get distance => null;

  UpcomingEvent({
    required this.title,
    required this.time,
    required this.date,
    required this.volunteerCount,
    required this.isActive,
  });
}

// NearbyEvent model
class NearbyEvent implements EventBase {
  @override
  final String title;
  @override
  final String distance;
  @override
  final String date;
  @override
  final String time;

  @override
  String? get volunteerCount => null;
  @override
  bool get isActive => false; // not applicable for nearby events

  NearbyEvent({
    required this.title,
    required this.distance,
    required this.date,
    required this.time,
  });
}

// Widget class
class Events extends StatelessWidget {
  final bool forUpcomingEvents;
  Events({super.key, required this.forUpcomingEvents});

  final List<EventBase> nearbyEvents = [
    NearbyEvent(title: 'Recycling Drive', distance: '1.2 km away', date: '25 Aug 2025', time: '11am'),
    NearbyEvent(title: 'Tree Planting', distance: '3.5 km away', date: '26 Aug 2025', time: '9am'),
    NearbyEvent(title: 'Lake Cleanup', distance: '5.0 km away', date: '27 Aug 2025', time: '2pm'),
  ];

  final List<EventBase> upcomingEvents = [
    UpcomingEvent(
      title: 'Community Garden',
      time: '9am',
      date: '28 Aug 2025',
      volunteerCount: '50+',
      isActive: true,
    ),
    UpcomingEvent(
      title: 'River Monitoring',
      time: '8am',
      date: '05 Sep 2025',
      volunteerCount: '30+',
      isActive: false,
    ),
    UpcomingEvent(
      title: 'Local Park Cleanup',
      time: '10am',
      date: '12 Sep 2025',
      volunteerCount: '100+',
      isActive: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _buildEventsSection();
  }

  Widget _buildEventsSection() {
    final events = forUpcomingEvents ? upcomingEvents : nearbyEvents;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              forUpcomingEvents ? 'Upcoming Events' : 'Nearby Events',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        events.isEmpty
            ? Container(
                height: 100,
                alignment: Alignment.center,
                child: Text(
                  forUpcomingEvents
                      ? 'No upcoming events found.'
                      : 'No nearby events found.',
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
                    return _buildEventCard(event);
                  },
                ),
              ),
      ],
    );
  }

  // Unified card builder
  Widget _buildEventCard(EventBase event) {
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
              child: Icon(
                Icons.event,
                size: 36,
                color: Colors.grey[400],
              ),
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
                    Icon(Icons.calendar_today, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(event.date, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(event.time, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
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
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      event.isActive ? 'Join Now!' : 'View Details',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
