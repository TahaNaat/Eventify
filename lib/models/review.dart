class Review {
  final String id;
  final String eventId;
  final String attendeeId;
  final int rating;
  final String? comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.eventId,
    required this.attendeeId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });
}

