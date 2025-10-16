class ReviewModel {
  final int? id;
  final int eventId;
  final int attendeeId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  ReviewModel({
    this.id,
    required this.eventId,
    required this.attendeeId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'event_id': eventId,
      'attendee_id': attendeeId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'],
      eventId: map['event_id'],
      attendeeId: map['attendee_id'],
      rating: map['rating'],
      comment: map['comment'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  ReviewModel copyWith({
    int? id,
    int? eventId,
    int? attendeeId,
    int? rating,
    String? comment,
    DateTime? createdAt,
  }) {
    return ReviewModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      attendeeId: attendeeId ?? this.attendeeId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}


