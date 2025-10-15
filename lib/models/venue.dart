class Venue {
  final String id;
  final String name;
  final String address;
  final String city;
  final String country;
  final String timezone;
  final double? geoLat;
  final double? geoLng;
  final int capacity;
  final List<String> images;
  final List<String> amenities;
  final String? contactEmail;
  final String? contactPhone;
  final DateTime createdAt;
  final DateTime updatedAt;

  Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.country,
    required this.timezone,
    this.geoLat,
    this.geoLng,
    required this.capacity,
    required this.images,
    required this.amenities,
    this.contactEmail,
    this.contactPhone,
    required this.createdAt,
    required this.updatedAt,
  });

  Venue copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? country,
    String? timezone,
    double? geoLat,
    double? geoLng,
    int? capacity,
    List<String>? images,
    List<String>? amenities,
    String? contactEmail,
    String? contactPhone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Venue(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      timezone: timezone ?? this.timezone,
      geoLat: geoLat ?? this.geoLat,
      geoLng: geoLng ?? this.geoLng,
      capacity: capacity ?? this.capacity,
      images: images ?? this.images,
      amenities: amenities ?? this.amenities,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
