import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/EventCard.dart';
import 'package:frontend/pages/campaign/event_list.dart';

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
    return _buildEventsSection(context);
  }

  Widget _buildEventsSection(BuildContext context) {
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
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EventsListPage(
                  title: forUpcomingEvents ? 'Upcoming Events' : 'Nearby Events',
                  events: events,
                  forUpcoming: forUpcomingEvents,
                ),
              ),
            );
          },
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
                    return EventCard(event: event,);
                  },
                ),
              ),
      ],
    );
  }

}
