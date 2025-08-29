class WasteRecord {
  final int id;
  final String description;
  final WasteMetrics metrics;
  final String latitude;
  final String longitude;
  final DateTime createdAt;
  final String image;

  WasteRecord({
    required this.id,
    required this.description,
    required this.metrics,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    required this.image,
  });

  factory WasteRecord.fromJson(Map<String, dynamic> json) {
    return WasteRecord(
      id: json['id'],
      description: json['description'],
      metrics: WasteMetrics.fromJson(json['metrics']),
      latitude: json['latitude'].toString(),
      longitude: json['longitude'].toString(),
      createdAt: DateTime.parse(json['created_at']),
      image: json['image'],
    );
  }
}

class WasteMetrics {
  final int points;
  final Map<String, double> categoryPercent;
  final List<String> detections;

  WasteMetrics({
    required this.points,
    required this.categoryPercent,
    required this.detections,
  });

  factory WasteMetrics.fromJson(Map<String, dynamic> json) {
    // Convert all category percent values to double explicitly
    final Map<String, double> categoryPercent = {};
    final Map<String, dynamic> categories = json['category_percent'] as Map<String, dynamic>;
    
    categories.forEach((key, value) {
      // Handle different numeric types and convert to double
      if (value is int) {
        categoryPercent[key] = value.toDouble();
      } else if (value is double) {
        categoryPercent[key] = value;
      } else if (value is String) {
        categoryPercent[key] = double.tryParse(value) ?? 0.0;
      } else {
        categoryPercent[key] = 0.0;
      }
    });

    return WasteMetrics(
      points: json['points'] as int,
      categoryPercent: categoryPercent,
      detections: List<String>.from(json['detections']),
    );
  }
}