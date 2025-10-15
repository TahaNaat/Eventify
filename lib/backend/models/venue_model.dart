class VenueModel {
  final int? id;
  final String name;
  final String address;
  final String city;
  final String country;
  final String timezone;
  final double? geoLat;
  final double? geoLng;
  final int capacity;
  final String? contactEmail;
  final String? contactPhone;
  final List<String> amenities;
  final List<String> images;
  final DateTime createdAt;
  final DateTime updatedAt;

  VenueModel({
    this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.country,
    required this.timezone,
    this.geoLat,
    this.geoLng,
    required this.capacity,
    this.contactEmail,
    this.contactPhone,
    this.amenities = const [],
    this.images = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'city': city,
      'country': country,
      'timezone': timezone,
      'geo_lat': geoLat,
      'geo_lng': geoLng,
      'capacity': capacity,
      'contact_email': contactEmail,
      'contact_phone': contactPhone,
      'amenities': amenities.join(','),
      'images': images.join(','),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory VenueModel.fromMap(Map<String, dynamic> map) {
    return VenueModel(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      city: map['city'],
      country: map['country'],
      timezone: map['timezone'],
      geoLat: map['geo_lat'],
      geoLng: map['geo_lng'],
      capacity: map['capacity'],
      contactEmail: map['contact_email'],
      contactPhone: map['contact_phone'],
      amenities: map['amenities'] != null
          ? (map['amenities'] as String)
              .split(',')
              .where((s) => s.isNotEmpty)
              .toList()
          : [],
      images: map['images'] != null
          ? (map['images'] as String)
              .split(',')
              .where((s) => s.isNotEmpty)
              .toList()
          : [],
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
    );
  }

  VenueModel copyWith({
    int? id,
    String? name,
    String? address,
    String? city,
    String? country,
    String? timezone,
    double? geoLat,
    double? geoLng,
    int? capacity,
    String? contactEmail,
    String? contactPhone,
    List<String>? amenities,
    List<String>? images,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VenueModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      timezone: timezone ?? this.timezone,
      geoLat: geoLat ?? this.geoLat,
      geoLng: geoLng ?? this.geoLng,
      capacity: capacity ?? this.capacity,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      amenities: amenities ?? this.amenities,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
