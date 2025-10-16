import '../database/database_helper.dart';
import '../models/review_model.dart';

class ReviewService {
  static final ReviewService _instance = ReviewService._internal();
  factory ReviewService() => _instance;
  ReviewService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all reviews
  Future<List<ReviewModel>> getAllReviews() async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        orderBy: 'created_at DESC',
      );
      return reviews.map((r) => ReviewModel.fromMap(r)).toList();
    } catch (e) {
      throw Exception('Failed to fetch all reviews: $e');
    }
  }

  // Get all reviews for an event
  Future<List<ReviewModel>> getReviewsByEvent(int eventId) async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        where: 'event_id = ?',
        whereArgs: [eventId],
        orderBy: 'created_at DESC',
      );
      return reviews.map((r) => ReviewModel.fromMap(r)).toList();
    } catch (e) {
      throw Exception('Failed to fetch reviews: $e');
    }
  }

  // Get reviews by user
  Future<List<ReviewModel>> getReviewsByUser(int userId) async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        where: 'attendee_id = ?',
        whereArgs: [userId],
        orderBy: 'created_at DESC',
      );
      return reviews.map((r) => ReviewModel.fromMap(r)).toList();
    } catch (e) {
      throw Exception('Failed to fetch user reviews: $e');
    }
  }

  // Create new review
  Future<ReviewModel> createReview(ReviewModel review) async {
    try {
      // Check if user already reviewed this event
      final existingReviews = await _dbHelper.query(
        'reviews',
        where: 'event_id = ? AND attendee_id = ?',
        whereArgs: [review.eventId, review.attendeeId],
      );

      if (existingReviews.isNotEmpty) {
        throw Exception('You have already reviewed this event');
      }

      final reviewId = await _dbHelper.insert('reviews', review.toMap());
      return review.copyWith(id: reviewId);
    } catch (e) {
      throw Exception('Failed to create review: $e');
    }
  }

  // Update review
  Future<ReviewModel?> updateReview(ReviewModel review) async {
    try {
      if (review.id == null)
        throw Exception('Review ID is required for update');

      await _dbHelper.update(
        'reviews',
        review.toMap(),
        where: 'id = ?',
        whereArgs: [review.id],
      );

      final reviews = await _dbHelper.query(
        'reviews',
        where: 'id = ?',
        whereArgs: [review.id],
      );

      if (reviews.isEmpty) return null;
      return ReviewModel.fromMap(reviews.first);
    } catch (e) {
      throw Exception('Failed to update review: $e');
    }
  }

  // Delete review
  Future<bool> deleteReview(int id) async {
    try {
      final result = await _dbHelper.delete(
        'reviews',
        where: 'id = ?',
        whereArgs: [id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete review: $e');
    }
  }

  // Get average rating for an event
  Future<double> getAverageRating(int eventId) async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        where: 'event_id = ?',
        whereArgs: [eventId],
      );

      if (reviews.isEmpty) return 0.0;

      final totalRating = reviews.fold<int>(
        0,
        (sum, review) => sum + (review['rating'] as int),
      );

      return totalRating / reviews.length;
    } catch (e) {
      throw Exception('Failed to calculate average rating: $e');
    }
  }

  // Get review count for an event
  Future<int> getReviewCount(int eventId) async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        where: 'event_id = ?',
        whereArgs: [eventId],
      );

      return reviews.length;
    } catch (e) {
      throw Exception('Failed to get review count: $e');
    }
  }

  // Check if user has reviewed an event
  Future<bool> hasUserReviewed(int eventId, int userId) async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        where: 'event_id = ? AND attendee_id = ?',
        whereArgs: [eventId, userId],
      );

      return reviews.isNotEmpty;
    } catch (e) {
      throw Exception('Failed to check review status: $e');
    }
  }

  // Get user's review for an event
  Future<ReviewModel?> getUserReview(int eventId, int userId) async {
    try {
      final reviews = await _dbHelper.query(
        'reviews',
        where: 'event_id = ? AND attendee_id = ?',
        whereArgs: [eventId, userId],
      );

      if (reviews.isEmpty) return null;
      return ReviewModel.fromMap(reviews.first);
    } catch (e) {
      throw Exception('Failed to get user review: $e');
    }
  }
}
