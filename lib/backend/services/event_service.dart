import '../database/database_helper.dart';
import '../models/event_model.dart';

class EventService {
  static final EventService _instance = EventService._internal();
  factory EventService() => _instance;
  EventService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all events
  Future<List<EventModel>> getAllEvents() async {
    try {
      final events = await _dbHelper.query(
        'events',
        orderBy: 'date ASC',
      );
      return events.map((e) => EventModel.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch events: $e');
    }
  }

  // Get events by organizer
  Future<List<EventModel>> getEventsByOrganizer(int organizerId) async {
    try {
      final events = await _dbHelper.query(
        'events',
        where: 'organizer_id = ?',
        whereArgs: [organizerId],
        orderBy: 'date ASC',
      );
      return events.map((e) => EventModel.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch organizer events: $e');
    }
  }

  // Get upcoming events
  Future<List<EventModel>> getUpcomingEvents() async {
    try {
      final now = DateTime.now().toIso8601String();
      final events = await _dbHelper.query(
        'events',
        where: 'date > ?',
        whereArgs: [now],
        orderBy: 'date ASC',
      );
      return events.map((e) => EventModel.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch upcoming events: $e');
    }
  }

  // Get event by ID
  Future<EventModel?> getEventById(int id) async {
    try {
      final events = await _dbHelper.query(
        'events',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (events.isEmpty) return null;
      return EventModel.fromMap(events.first);
    } catch (e) {
      throw Exception('Failed to fetch event: $e');
    }
  }

  // Create new event
  Future<EventModel> createEvent(EventModel event) async {
    try {
      final eventId = await _dbHelper.insert('events', event.toMap());
      return event.copyWith(id: eventId);
    } catch (e) {
      throw Exception('Failed to create event: $e');
    }
  }

  // Update event
  Future<EventModel?> updateEvent(EventModel event) async {
    try {
      if (event.id == null) throw Exception('Event ID is required for update');

      await _dbHelper.update(
        'events',
        event.toMap(),
        where: 'id = ?',
        whereArgs: [event.id],
      );

      return await getEventById(event.id!);
    } catch (e) {
      throw Exception('Failed to update event: $e');
    }
  }

  // Delete event
  Future<bool> deleteEvent(int id) async {
    try {
      // Delete related reviews first
      await _dbHelper.delete(
        'reviews',
        where: 'event_id = ?',
        whereArgs: [id],
      );

      // Delete related tickets
      await _dbHelper.delete(
        'tickets',
        where: 'event_id = ?',
        whereArgs: [id],
      );

      // Delete the event
      final result = await _dbHelper.delete(
        'events',
        where: 'id = ?',
        whereArgs: [id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }

  // Search events
  Future<List<EventModel>> searchEvents(String query) async {
    try {
      final events = await _dbHelper.query(
        'events',
        where: 'title LIKE ? OR description LIKE ? OR location LIKE ?',
        whereArgs: ['%$query%', '%$query%', '%$query%'],
        orderBy: 'date ASC',
      );
      return events.map((e) => EventModel.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Failed to search events: $e');
    }
  }

  // Get events by category
  Future<List<EventModel>> getEventsByCategory(EventCategory category) async {
    try {
      final events = await _dbHelper.query(
        'events',
        where: 'category = ?',
        whereArgs: [category.name],
        orderBy: 'date ASC',
      );
      return events.map((e) => EventModel.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch events by category: $e');
    }
  }

  // Get events by venue
  Future<List<EventModel>> getEventsByVenue(int venueId) async {
    try {
      final events = await _dbHelper.query(
        'events',
        where: 'venue_id = ?',
        whereArgs: [venueId],
        orderBy: 'date ASC',
      );
      return events.map((e) => EventModel.fromMap(e)).toList();
    } catch (e) {
      throw Exception('Failed to fetch events by venue: $e');
    }
  }
}

