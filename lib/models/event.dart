enum EventCategory {
  concert,
  hackathon,
  conference,
  workshop,
  meetup,
  sports,
  festival,
  other,
}

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final double? latitude;
  final double? longitude;
  final String organizerId;
  final double price;
  final EventCategory category;
  final String? venueId;
  final String? imageUrl;

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.location,
    this.latitude,
    this.longitude,
    required this.organizerId,
    required this.price,
    required this.category,
    this.venueId,
    this.imageUrl,
  });

  String get categoryName {
    return category.name.substring(0, 1).toUpperCase() +
        category.name.substring(1);
  }

  Event copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    String? location,
    double? latitude,
    double? longitude,
    String? organizerId,
    double? price,
    EventCategory? category,
    String? venueId,
    String? imageUrl,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      organizerId: organizerId ?? this.organizerId,
      price: price ?? this.price,
      category: category ?? this.category,
      venueId: venueId ?? this.venueId,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
