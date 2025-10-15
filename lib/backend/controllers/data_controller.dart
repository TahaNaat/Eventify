import 'package:flutter/material.dart';
import '../services/event_service.dart';
import '../services/venue_service.dart';
import '../services/review_service.dart';
import '../services/ticket_service.dart';
import '../models/event_model.dart';
import '../models/venue_model.dart';
import '../models/review_model.dart';
import '../models/ticket_model.dart';

class DataController extends ChangeNotifier {
  final EventService _eventService = EventService();
  final VenueService _venueService = VenueService();
  final ReviewService _reviewService = ReviewService();
  final TicketService _ticketService = TicketService();

  // Events
  List<EventModel> _events = [];
  List<EventModel> _upcomingEvents = [];
  EventModel? _selectedEvent;
  bool _eventsLoading = false;

  // Venues
  List<VenueModel> _venues = [];
  VenueModel? _selectedVenue;
  bool _venuesLoading = false;

  // Reviews
  List<ReviewModel> _reviews = [];
  bool _reviewsLoading = false;

  // Tickets
  List<TicketModel> _userTickets = [];
  bool _ticketsLoading = false;

  // Getters
  List<EventModel> get events => _events;
  List<EventModel> get upcomingEvents => _upcomingEvents;
  EventModel? get selectedEvent => _selectedEvent;
  bool get eventsLoading => _eventsLoading;

  List<VenueModel> get venues => _venues;
  VenueModel? get selectedVenue => _selectedVenue;
  bool get venuesLoading => _venuesLoading;

  List<ReviewModel> get reviews => _reviews;
  bool get reviewsLoading => _reviewsLoading;

  List<TicketModel> get userTickets => _userTickets;
  bool get ticketsLoading => _ticketsLoading;

  // Event operations
  Future<void> loadEvents() async {
    _setEventsLoading(true);
    try {
      _events = await _eventService.getAllEvents();
      _upcomingEvents = await _eventService.getUpcomingEvents();
      notifyListeners();
    } catch (e) {
      print('Error loading events: $e');
    } finally {
      _setEventsLoading(false);
    }
  }

  Future<void> loadEventById(int id) async {
    try {
      _selectedEvent = await _eventService.getEventById(id);
      notifyListeners();
    } catch (e) {
      print('Error loading event: $e');
    }
  }

  Future<bool> createEvent(EventModel event) async {
    try {
      final createdEvent = await _eventService.createEvent(event);
      _events.add(createdEvent);
      await loadEvents(); // Refresh the list
      notifyListeners();
      return true;
    } catch (e) {
      print('Error creating event: $e');
      return false;
    }
  }

  Future<bool> updateEvent(EventModel event) async {
    try {
      final updatedEvent = await _eventService.updateEvent(event);
      if (updatedEvent != null) {
        final index = _events.indexWhere((e) => e.id == event.id);
        if (index != -1) {
          _events[index] = updatedEvent;
        }
        if (_selectedEvent?.id == event.id) {
          _selectedEvent = updatedEvent;
        }
        await loadEvents(); // Refresh the list
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating event: $e');
      return false;
    }
  }

  Future<bool> deleteEvent(int id) async {
    try {
      final success = await _eventService.deleteEvent(id);
      if (success) {
        _events.removeWhere((e) => e.id == id);
        _upcomingEvents.removeWhere((e) => e.id == id);
        if (_selectedEvent?.id == id) {
          _selectedEvent = null;
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error deleting event: $e');
      return false;
    }
  }

  // Venue operations
  Future<void> loadVenues() async {
    _setVenuesLoading(true);
    try {
      _venues = await _venueService.getAllVenues();
      notifyListeners();
    } catch (e) {
      print('Error loading venues: $e');
    } finally {
      _setVenuesLoading(false);
    }
  }

  Future<void> loadVenueById(int id) async {
    try {
      _selectedVenue = await _venueService.getVenueById(id);
      notifyListeners();
    } catch (e) {
      print('Error loading venue: $e');
    }
  }

  Future<bool> createVenue(VenueModel venue) async {
    try {
      final createdVenue = await _venueService.createVenue(venue);
      _venues.add(createdVenue);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error creating venue: $e');
      return false;
    }
  }

  Future<bool> updateVenue(VenueModel venue) async {
    try {
      final updatedVenue = await _venueService.updateVenue(venue);
      if (updatedVenue != null) {
        final index = _venues.indexWhere((v) => v.id == venue.id);
        if (index != -1) {
          _venues[index] = updatedVenue;
        }
        if (_selectedVenue?.id == venue.id) {
          _selectedVenue = updatedVenue;
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating venue: $e');
      return false;
    }
  }

  Future<bool> deleteVenue(int id) async {
    try {
      final success = await _venueService.deleteVenue(id);
      if (success) {
        _venues.removeWhere((v) => v.id == id);
        if (_selectedVenue?.id == id) {
          _selectedVenue = null;
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error deleting venue: $e');
      return false;
    }
  }

  // Review operations
  Future<void> loadReviewsByEvent(int eventId) async {
    _setReviewsLoading(true);
    try {
      _reviews = await _reviewService.getReviewsByEvent(eventId);
      notifyListeners();
    } catch (e) {
      print('Error loading reviews: $e');
    } finally {
      _setReviewsLoading(false);
    }
  }

  Future<bool> createReview(ReviewModel review) async {
    try {
      final createdReview = await _reviewService.createReview(review);
      _reviews.add(createdReview);
      notifyListeners();
      return true;
    } catch (e) {
      print('Error creating review: $e');
      return false;
    }
  }

  Future<bool> deleteReview(int id) async {
    try {
      final success = await _reviewService.deleteReview(id);
      if (success) {
        _reviews.removeWhere((r) => r.id == id);
        notifyListeners();
      }
      return success;
    } catch (e) {
      print('Error deleting review: $e');
      return false;
    }
  }

  Future<double> getAverageRating(int eventId) async {
    try {
      return await _reviewService.getAverageRating(eventId);
    } catch (e) {
      print('Error getting average rating: $e');
      return 0.0;
    }
  }

  Future<int> getReviewCount(int eventId) async {
    try {
      return await _reviewService.getReviewCount(eventId);
    } catch (e) {
      print('Error getting review count: $e');
      return 0;
    }
  }

  // Ticket operations
  Future<void> loadUserTickets(int userId) async {
    _setTicketsLoading(true);
    try {
      _userTickets = await _ticketService.getTicketsByUser(userId);
      notifyListeners();
    } catch (e) {
      print('Error loading user tickets: $e');
    } finally {
      _setTicketsLoading(false);
    }
  }

  Future<TicketModel?> purchaseTicket({
    required int eventId,
    required int userId,
    required double price,
    required String paymentMethod,
  }) async {
    try {
      final ticket = await _ticketService.purchaseTicket(
        eventId: eventId,
        userId: userId,
        price: price,
        paymentMethod: paymentMethod,
      );

      _userTickets.add(ticket);
      notifyListeners();
      return ticket;
    } catch (e) {
      print('Error purchasing ticket: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> completePayment({
    required int ticketId,
    required String paymentMethod,
    required double amount,
  }) async {
    try {
      return await _ticketService.completePayment(
        ticketId: ticketId,
        paymentMethod: paymentMethod,
        amount: amount,
      );
    } catch (e) {
      print('Error completing payment: $e');
      return null;
    }
  }

  // Helper methods
  void _setEventsLoading(bool loading) {
    _eventsLoading = loading;
    notifyListeners();
  }

  void _setVenuesLoading(bool loading) {
    _venuesLoading = loading;
    notifyListeners();
  }

  void _setReviewsLoading(bool loading) {
    _reviewsLoading = loading;
    notifyListeners();
  }

  void _setTicketsLoading(bool loading) {
    _ticketsLoading = loading;
    notifyListeners();
  }

  // Clear data
  void clearData() {
    _events.clear();
    _upcomingEvents.clear();
    _selectedEvent = null;
    _venues.clear();
    _selectedVenue = null;
    _reviews.clear();
    _userTickets.clear();
    notifyListeners();
  }
}
