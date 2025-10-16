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

class EventModel {
  final int? id;
  final String title;
  final String description;
  final DateTime date;
  final String location;
  final double? latitude;
  final double? longitude;
  final int organizerId;
  final double price;
  final EventCategory category;
  final int? venueId;
  final String? imageUrl;
  final DateTime createdAt;

  EventModel({
    this.id,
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
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'organizer_id': organizerId,
      'price': price,
      'category': category.name,
      'venue_id': venueId,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      date: DateTime.parse(map['date']),
      location: map['location'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      organizerId: map['organizer_id'],
      price: map['price'].toDouble(),
      category: EventCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => EventCategory.other,
      ),
      venueId: map['venue_id'],
      imageUrl: map['image_url'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  EventModel copyWith({
    int? id,
    String? title,
    String? description,
    DateTime? date,
    String? location,
    double? latitude,
    double? longitude,
    int? organizerId,
    double? price,
    EventCategory? category,
    int? venueId,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return EventModel(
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
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get categoryName {
    return category.name.substring(0, 1).toUpperCase() +
        category.name.substring(1);
  }
}


