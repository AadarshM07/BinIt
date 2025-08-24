import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/EventCard.dart';
import 'package:frontend/pages/campaign/cards/upcoming_Events.dart';
class EventsListPage extends StatelessWidget {
  final String title;
  final List<EventBase> events;
  final bool forUpcoming;

  const EventsListPage({
    super.key,
    required this.title,
    required this.events,
    required this.forUpcoming,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  elevation: 0,
  backgroundColor: Colors.transparent,
  centerTitle: true,
  title: Text(
    title,
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w600,
      color: Colors.white,
      letterSpacing: 0.5,
    ),
  ),
  leading: IconButton(
    icon: const Icon(Icons.arrow_back_ios_new_sharp, color: Color.fromARGB(255, 255, 255, 255), size: 20),
    onPressed: () => Navigator.of(context).pop(),
  ),
  flexibleSpace: Container(
    decoration: const BoxDecoration(
      color: Colors.green,
      boxShadow: [
        BoxShadow(
          color: Colors.black26,
          offset: Offset(0, 3),
          blurRadius: 8,
        )
      ],
    ),
  ),
),

      body: events.isEmpty
          ? Center(
              child: Text(
                forUpcoming ? 'No upcoming events found.' : 'No nearby events found.',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 255,
                    child: EventCard(event:event),
                  ),
                );
              },
            ),
    );
  }
}
