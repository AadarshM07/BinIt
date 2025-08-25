import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/EventCard.dart';
import 'package:frontend/pages/campaign/cards/upcoming_Events.dart';
class EventsGrid extends StatelessWidget {
  final String searchQuery;
  EventsGrid({super.key, required this.searchQuery});

  final List<Event> allEvents = Events(type: 'upcoming',).allEvents; // reuse same data

  @override
  Widget build(BuildContext context) {
    // ✅ Only search upcoming
    final filteredEvents = allEvents.where((event) {
      final titleMatch = event.title.toLowerCase().contains(searchQuery);
      final descMatch = event.description.toLowerCase().contains(searchQuery);
      return titleMatch || descMatch;
    }).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    if (filteredEvents.isEmpty) {
      return Container(
        height: 120,
        alignment: Alignment.center,
        child: Text(
          'No matching events found.',
          style: TextStyle(color: Colors.grey[600], fontSize: 16),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Search Results',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
 LayoutBuilder(
  builder: (context, constraints) {
    // Each card should take half width (2 columns)
    final itemWidth = (constraints.maxWidth / 2) - 16; // minus spacing
    // Decide your desired height for the card (e.g. 250)
    final itemHeight = 240.0; 
    final aspectRatio = itemWidth / itemHeight;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: aspectRatio,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: filteredEvents.length,
      itemBuilder: (context, index) {
        return EventCard(event: filteredEvents[index], type: "upcoming");
      },
    );
  },
)

      ],
    );
  }
}
