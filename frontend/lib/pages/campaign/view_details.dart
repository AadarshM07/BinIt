import 'package:flutter/material.dart';
import 'package:frontend/pages/campaign/cards/upcoming_Events.dart';

class EventDetailsPage extends StatelessWidget {
  final EventBase event;

  const EventDetailsPage({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          event.title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF43A047), Color(0xFF66BB6A)], // match Campaigns gradient
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big placeholder image
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Icon(Icons.event, size: 80, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),

            // Details
            Text(
              event.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(event.date),
                const SizedBox(width: 16),
                const Icon(Icons.access_time, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(event.time),
              ],
            ),
            const SizedBox(height: 16),

            if (event.volunteerCount != null)
              Text("${event.volunteerCount} volunteers joined",
                  style: const TextStyle(color: Colors.black54)),

            if (event.distance != null)
              Text("📍 ${event.distance}",
                  style: const TextStyle(color: Colors.black54)),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () {
                // Example: join action
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Joined Event 🚀")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                minimumSize: const Size(double.infinity, 48),
              ),
              child: Text(event.isActive ? "Join Now!" : "Closed"),
            ),
          ],
        ),
      ),
    );
  }
}
