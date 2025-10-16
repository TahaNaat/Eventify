import '../database/database_helper.dart';
import '../models/venue_model.dart';

class VenueService {
  static final VenueService _instance = VenueService._internal();
  factory VenueService() => _instance;
  VenueService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all venues
  Future<List<VenueModel>> getAllVenues() async {
    try {
      final venues = await _dbHelper.query(
        'venues',
        orderBy: 'name ASC',
      );
      return venues.map((v) => VenueModel.fromMap(v)).toList();
    } catch (e) {
      throw Exception('Failed to fetch venues: $e');
    }
  }

  // Get venue by ID
  Future<VenueModel?> getVenueById(int id) async {
    try {
      final venues = await _dbHelper.query(
        'venues',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (venues.isEmpty) return null;
      return VenueModel.fromMap(venues.first);
    } catch (e) {
      throw Exception('Failed to fetch venue: $e');
    }
  }

  // Create new venue
  Future<VenueModel> createVenue(VenueModel venue) async {
    try {
      final venueId = await _dbHelper.insert('venues', venue.toMap());
      return venue.copyWith(id: venueId);
    } catch (e) {
      throw Exception('Failed to create venue: $e');
    }
  }

  // Update venue
  Future<VenueModel?> updateVenue(VenueModel venue) async {
    try {
      if (venue.id == null) throw Exception('Venue ID is required for update');

      final updatedVenue = venue.copyWith(updatedAt: DateTime.now());

      await _dbHelper.update(
        'venues',
        updatedVenue.toMap(),
        where: 'id = ?',
        whereArgs: [venue.id],
      );

      return await getVenueById(venue.id!);
    } catch (e) {
      throw Exception('Failed to update venue: $e');
    }
  }

  // Delete venue
  Future<bool> deleteVenue(int id) async {
    try {
      // Update events that reference this venue
      await _dbHelper.update(
        'events',
        {'venue_id': null},
        where: 'venue_id = ?',
        whereArgs: [id],
      );

      // Delete the venue
      final result = await _dbHelper.delete(
        'venues',
        where: 'id = ?',
        whereArgs: [id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete venue: $e');
    }
  }

  // Search venues
  Future<List<VenueModel>> searchVenues(String query) async {
    try {
      final venues = await _dbHelper.query(
        'venues',
        where: 'name LIKE ? OR address LIKE ? OR city LIKE ? OR country LIKE ?',
        whereArgs: ['%$query%', '%$query%', '%$query%', '%$query%'],
        orderBy: 'name ASC',
      );
      return venues.map((v) => VenueModel.fromMap(v)).toList();
    } catch (e) {
      throw Exception('Failed to search venues: $e');
    }
  }

  // Get venues by city
  Future<List<VenueModel>> getVenuesByCity(String city) async {
    try {
      final venues = await _dbHelper.query(
        'venues',
        where: 'city = ?',
        whereArgs: [city],
        orderBy: 'name ASC',
      );
      return venues.map((v) => VenueModel.fromMap(v)).toList();
    } catch (e) {
      throw Exception('Failed to fetch venues by city: $e');
    }
  }

  // Get venues by capacity range
  Future<List<VenueModel>> getVenuesByCapacity({
    required int minCapacity,
    int? maxCapacity,
  }) async {
    try {
      String whereClause = 'capacity >= ?';
      List<dynamic> whereArgs = [minCapacity];

      if (maxCapacity != null) {
        whereClause += ' AND capacity <= ?';
        whereArgs.add(maxCapacity);
      }

      final venues = await _dbHelper.query(
        'venues',
        where: whereClause,
        whereArgs: whereArgs,
        orderBy: 'capacity ASC',
      );
      return venues.map((v) => VenueModel.fromMap(v)).toList();
    } catch (e) {
      throw Exception('Failed to fetch venues by capacity: $e');
    }
  }
}


