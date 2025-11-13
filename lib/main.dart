import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'router.dart';
import 'models/user.dart';
import 'models/event.dart';
import 'models/venue.dart';
import 'models/review.dart';
import 'models/ticket.dart';
import 'models/mock_data.dart';
import 'backend/controllers/auth_controller.dart';
import 'backend/controllers/data_controller.dart';
import 'backend/database/database_helper.dart';
import 'backend/models/user_model.dart' as backend;
import 'backend/models/event_model.dart' as backend;
import 'backend/models/venue_model.dart' as backend;
import 'backend/models/review_model.dart' as backend;
import 'backend/models/ticket_model.dart' as backend;
import 'backend/models/payment_model.dart' as backend;
import 'backend/services/payment_service.dart';
import 'backend/services/email_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  final dbHelper = DatabaseHelper();
  await dbHelper.database; // This will create the database if it doesn't exist

  // Initialize payment service in mock mode by default so developers can
  // test the payment flow locally with fake credentials.
  await PaymentService.instance.init(
    useMock: true,
    publishableKey: 'pk_test_FAKE_PUBLISHABLE_KEY', // FAKE key for local testing
  );

  // Initialize email service in mock mode by default.
  // In production, configure with real SMTP credentials (Gmail, SendGrid, etc.)
  EmailService.instance.init(
    useMock: false, // Set to false and provide config for real emails
    config: EmailConfig.gmail(
      email: '1testingg1@gmail.com',
      password: 'qctx sxbz dpqf kgqh',
      fromName: 'Eventify',
    ),
  );

  runApp(const AppStateProvider(child: EventifyApp()));
}

class EventifyApp extends StatelessWidget {
  const EventifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eventify - Event Management Made Simple',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRouter.auth,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}

class AppState extends InheritedWidget {
  final User? currentUser;
  final List<User> users;
  final List<Event> events;
  final List<Venue> venues;
  final List<Review> reviews;
  final List<Ticket> tickets;
  final List<Payment> payments;
  final AuthController authController;
  final DataController dataController;
  final Function(User?) setCurrentUser;
  final Function(User) addUser;
  final Function(Review) addReview;
  final Function(Ticket) addTicket;
  final Function(Payment) addPayment;
  final Function(Event) addEvent;
  final Function(Event) updateEvent;
  final Function(String) deleteEvent;
  final Function(Venue) addVenue;
  final Function(Venue) updateVenue;
  final Function(String) deleteVenue;
  final Function(String?, String?, String?, String?) updateProfile;

  const AppState({
    super.key,
    required super.child,
    required this.currentUser,
    required this.users,
    required this.events,
    required this.venues,
    required this.reviews,
    required this.tickets,
    required this.payments,
    required this.authController,
    required this.dataController,
    required this.setCurrentUser,
    required this.addUser,
    required this.addReview,
    required this.addTicket,
    required this.addPayment,
    required this.addEvent,
    required this.updateEvent,
    required this.deleteEvent,
    required this.addVenue,
    required this.updateVenue,
    required this.deleteVenue,
    required this.updateProfile,
  });

  static AppState? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppState>();
  }

  @override
  bool updateShouldNotify(AppState oldWidget) {
    return currentUser != oldWidget.currentUser ||
        users != oldWidget.users ||
        events != oldWidget.events ||
        venues != oldWidget.venues ||
        reviews != oldWidget.reviews ||
        tickets != oldWidget.tickets ||
        payments != oldWidget.payments;
  }
}

class AppStateProvider extends StatefulWidget {
  final Widget child;

  const AppStateProvider({super.key, required this.child});

  @override
  State<AppStateProvider> createState() => _AppStateProviderState();
}

class _AppStateProviderState extends State<AppStateProvider> {
  final AuthController _authController = AuthController();
  final DataController _dataController = DataController();

  User? _currentUser;
  late List<User> _users;
  late List<Event> _events;
  late List<Venue> _venues;
  late List<Review> _reviews;
  late List<Ticket> _tickets;
  late List<Payment> _payments;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _setupListeners();
  }

  void _initializeData() {
    // Initialize with mock data for now
    _users = List.from(MockData.users);
    _events = List.from(MockData.events);
    _venues = List.from(MockData.venues);
    _reviews = List.from(MockData.reviews);
    _tickets = List.from(MockData.tickets);
    _payments = List.from(MockData.payments);

    // Load data from database
    _loadDataFromDatabase();
  }

  void _setupListeners() {
    _authController.addListener(() {
      if (_authController.currentUser != null) {
        _currentUser =
            _convertBackendUserToFrontend(_authController.currentUser!);
      } else {
        _currentUser = null;
      }
      setState(() {});
    });
  }

  Future<void> _loadDataFromDatabase() async {
    try {
      await _dataController.loadEvents();
      await _dataController.loadVenues();

      // Convert backend models to frontend models
      _events =
          _dataController.events.map(_convertBackendEventToFrontend).toList();
      _venues =
          _dataController.venues.map(_convertBackendVenueToFrontend).toList();

      // Load reviews, tickets, and users from database
      await _dataController.loadReviews();
      await _dataController.loadTickets();
      await _dataController.loadPayments();
      await _dataController.loadUsers();

      // Convert backend models to frontend models
      _reviews =
          _dataController.reviews.map(_convertBackendReviewToFrontend).toList();
      _tickets =
          _dataController.tickets.map(_convertBackendTicketToFrontend).toList();
      _payments = _dataController.payments
          .map(_convertBackendPaymentToFrontend)
          .toList();
      _users =
          _dataController.users.map(_convertBackendUserToFrontend).toList();

      setState(() {});
    } catch (e) {
      print('Error loading data from database: $e');
    }
  }

  // Conversion methods between backend and frontend models
  User _convertBackendUserToFrontend(backend.UserModel backendUser) {
    return User(
      id: backendUser.id.toString(),
      name: backendUser.username,
      email: backendUser.email,
      password: '', // Don't expose password
      phone: backendUser.phone,
      avatar: backendUser.avatar,
      createdAt: backendUser.createdAt,
      eventsAttended: backendUser.eventsAttended,
      ticketIds: backendUser.ticketIds,
    );
  }

  Event _convertBackendEventToFrontend(backend.EventModel backendEvent) {
    return Event(
      id: backendEvent.id.toString(),
      title: backendEvent.title,
      description: backendEvent.description,
      date: backendEvent.date,
      location: backendEvent.location,
      latitude: backendEvent.latitude,
      longitude: backendEvent.longitude,
      organizerId: backendEvent.organizerId.toString(),
      price: backendEvent.price,
      category: _convertBackendCategoryToFrontend(backendEvent.category),
      venueId: backendEvent.venueId?.toString(),
      imageUrl: backendEvent.imageUrl,
    );
  }

  Venue _convertBackendVenueToFrontend(backend.VenueModel backendVenue) {
    return Venue(
      id: backendVenue.id.toString(),
      name: backendVenue.name,
      address: backendVenue.address,
      city: backendVenue.city,
      country: backendVenue.country,
      timezone: backendVenue.timezone,
      geoLat: backendVenue.geoLat,
      geoLng: backendVenue.geoLng,
      capacity: backendVenue.capacity,
      contactEmail: backendVenue.contactEmail,
      contactPhone: backendVenue.contactPhone,
      amenities: backendVenue.amenities,
      images: backendVenue.images,
      createdAt: backendVenue.createdAt,
      updatedAt: backendVenue.updatedAt,
    );
  }

  EventCategory _convertBackendCategoryToFrontend(
      backend.EventCategory backendCategory) {
    switch (backendCategory) {
      case backend.EventCategory.concert:
        return EventCategory.concert;
      case backend.EventCategory.hackathon:
        return EventCategory.hackathon;
      case backend.EventCategory.conference:
        return EventCategory.conference;
      case backend.EventCategory.workshop:
        return EventCategory.workshop;
      case backend.EventCategory.meetup:
        return EventCategory.meetup;
      case backend.EventCategory.sports:
        return EventCategory.sports;
      case backend.EventCategory.festival:
        return EventCategory.festival;
      case backend.EventCategory.other:
        return EventCategory.other;
    }
  }

  // Convert frontend review to backend review
  backend.ReviewModel _convertFrontendReviewToBackend(Review frontendReview) {
    return backend.ReviewModel(
      eventId: int.tryParse(frontendReview.eventId) ?? 0,
      attendeeId: int.tryParse(frontendReview.attendeeId) ?? 0,
      rating: frontendReview.rating,
      comment: frontendReview.comment,
      createdAt: frontendReview.createdAt,
    );
  }

  // Convert backend review to frontend review
  Review _convertBackendReviewToFrontend(backend.ReviewModel backendReview) {
    return Review(
      id: backendReview.id.toString(),
      eventId: backendReview.eventId.toString(),
      attendeeId: backendReview.attendeeId.toString(),
      rating: backendReview.rating,
      comment: backendReview.comment,
      createdAt: backendReview.createdAt,
    );
  }

  // Convert frontend ticket to backend ticket
  backend.TicketModel _convertFrontendTicketToBackend(Ticket frontendTicket) {
    return backend.TicketModel(
      eventId: int.tryParse(frontendTicket.eventId) ?? 0,
      userId: int.tryParse(frontendTicket.userId) ?? 0,
      price: frontendTicket.price,
      status: _convertFrontendTicketStatusToBackend(frontendTicket.status),
      paymentMethod: frontendTicket.paymentMethod?.name ?? 'stripe',
      purchasedAt: frontendTicket.purchasedAt,
      qrCode: frontendTicket.qrCode ?? '',
    );
  }

  // Convert backend ticket to frontend ticket
  Ticket _convertBackendTicketToFrontend(backend.TicketModel backendTicket) {
    return Ticket(
      id: backendTicket.id.toString(),
      eventId: backendTicket.eventId.toString(),
      userId: backendTicket.userId.toString(),
      price: backendTicket.price,
      status: _convertBackendTicketStatus(backendTicket.status),
      paymentMethod:
          _convertPaymentMethod(backendTicket.paymentMethod ?? 'stripe'),
      purchasedAt: backendTicket.purchasedAt,
      qrCode: backendTicket.qrCode,
    );
  }

  // Convert frontend payment to backend payment
  backend.PaymentModel _convertFrontendPaymentToBackend(
      Payment frontendPayment) {
    return backend.PaymentModel(
      ticketId: int.tryParse(frontendPayment.ticketId) ?? 0,
      transactionId: frontendPayment.transactionId,
      amount: frontendPayment.amount,
      currency: frontendPayment.currency,
      paymentDate: frontendPayment.paymentDate,
      paymentStatus:
          _convertStringToPaymentStatus(frontendPayment.paymentStatus),
    );
  }

  // Convert backend payment to frontend payment
  Payment _convertBackendPaymentToFrontend(
      backend.PaymentModel backendPayment) {
    return Payment(
      id: backendPayment.id.toString(),
      ticketId: backendPayment.ticketId.toString(),
      transactionId: backendPayment.transactionId,
      amount: backendPayment.amount,
      currency: backendPayment.currency,
      paymentDate: backendPayment.paymentDate,
      paymentStatus: backendPayment.paymentStatus.name,
    );
  }

  // Helper methods for status conversions
  TicketStatus _convertBackendTicketStatus(backend.TicketStatus status) {
    switch (status) {
      case backend.TicketStatus.paid:
        return TicketStatus.paid;
      case backend.TicketStatus.pending:
        return TicketStatus.pending;
      case backend.TicketStatus.cancelled:
        return TicketStatus.cancelled;
    }
  }

  backend.TicketStatus _convertFrontendTicketStatusToBackend(
      TicketStatus status) {
    switch (status) {
      case TicketStatus.paid:
        return backend.TicketStatus.paid;
      case TicketStatus.pending:
        return backend.TicketStatus.pending;
      case TicketStatus.cancelled:
        return backend.TicketStatus.cancelled;
    }
  }

  PaymentMethod _convertPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'stripe':
        return PaymentMethod.stripe;
      case 'paypal':
        return PaymentMethod.paypal;
      case 'cash':
        return PaymentMethod.cash;
      case 'other':
        return PaymentMethod.other;
      default:
        return PaymentMethod.stripe;
    }
  }

  backend.PaymentStatus _convertStringToPaymentStatus(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return backend.PaymentStatus.completed;
      case 'pending':
        return backend.PaymentStatus.pending;
      case 'failed':
        return backend.PaymentStatus.failed;
      case 'refunded':
        return backend.PaymentStatus.refunded;
      default:
        return backend.PaymentStatus.pending;
    }
  }

  void _setCurrentUser(User? user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _addUser(User user) {
    setState(() {
      _users.add(user);
    });
  }

  void _addReview(Review review) async {
    try {
      // Convert frontend review to backend model
      final backendReview = _convertFrontendReviewToBackend(review);
      final success = await _dataController.createReview(backendReview);
      if (success) {
        setState(() {
          _reviews.add(review);
        });
      }
    } catch (e) {
      print('Error adding review: $e');
    }
  }

  void _addTicket(Ticket ticket) async {
    try {
      // Convert frontend ticket to backend model
      final backendTicket = _convertFrontendTicketToBackend(ticket);
      final success = await _dataController.createTicket(backendTicket);
      if (success) {
        setState(() {
          _tickets.add(ticket);
        });
      }
    } catch (e) {
      print('Error adding ticket: $e');
    }
  }

  void _addPayment(Payment payment) async {
    try {
      // Convert frontend payment to backend model
      final backendPayment = _convertFrontendPaymentToBackend(payment);
      final success = await _dataController.createPayment(backendPayment);
      if (success) {
        setState(() {
          _payments.add(payment);
        });
      }
    } catch (e) {
      print('Error adding payment: $e');
    }
  }

  Future<void> _addEvent(Event event) async {
    try {
      final backendEvent = _convertFrontendEventToBackend(event);
      final success = await _dataController.createEvent(backendEvent);
      if (success) {
        await _loadDataFromDatabase();
      }
    } catch (e) {
      print('Error adding event: $e');
    }
  }

  Future<void> _updateEvent(Event updatedEvent) async {
    try {
      final backendEvent = _convertFrontendEventToBackend(updatedEvent);
      final success = await _dataController.updateEvent(backendEvent);
      if (success) {
        await _loadDataFromDatabase();
      }
    } catch (e) {
      print('Error updating event: $e');
    }
  }

  Future<void> _deleteEvent(String eventId) async {
    try {
      final success = await _dataController.deleteEvent(int.parse(eventId));
      if (success) {
        await _loadDataFromDatabase();
      }
    } catch (e) {
      print('Error deleting event: $e');
    }
  }

  Future<void> _addVenue(Venue venue) async {
    try {
      final backendVenue = _convertFrontendVenueToBackend(venue);
      final success = await _dataController.createVenue(backendVenue);
      if (success) {
        await _loadDataFromDatabase();
      }
    } catch (e) {
      print('Error adding venue: $e');
    }
  }

  Future<void> _updateVenue(Venue updatedVenue) async {
    try {
      final backendVenue = _convertFrontendVenueToBackend(updatedVenue);
      final success = await _dataController.updateVenue(backendVenue);
      if (success) {
        await _loadDataFromDatabase();
      }
    } catch (e) {
      print('Error updating venue: $e');
    }
  }

  Future<void> _deleteVenue(String venueId) async {
    try {
      final success = await _dataController.deleteVenue(int.parse(venueId));
      if (success) {
        await _loadDataFromDatabase();
      }
    } catch (e) {
      print('Error deleting venue: $e');
    }
  }

  // Conversion methods from frontend to backend models
  backend.EventModel _convertFrontendEventToBackend(Event frontendEvent) {
    return backend.EventModel(
      id: frontendEvent.id.isNotEmpty ? int.parse(frontendEvent.id) : null,
      title: frontendEvent.title,
      description: frontendEvent.description,
      date: frontendEvent.date,
      location: frontendEvent.location,
      latitude: frontendEvent.latitude,
      longitude: frontendEvent.longitude,
      organizerId: int.parse(frontendEvent.organizerId),
      price: frontendEvent.price,
      category: _convertFrontendCategoryToBackend(frontendEvent.category),
      venueId: frontendEvent.venueId != null
          ? int.parse(frontendEvent.venueId!)
          : null,
      imageUrl: frontendEvent.imageUrl,
      createdAt: DateTime.now(),
    );
  }

  backend.VenueModel _convertFrontendVenueToBackend(Venue frontendVenue) {
    return backend.VenueModel(
      id: frontendVenue.id.isNotEmpty ? int.parse(frontendVenue.id) : null,
      name: frontendVenue.name,
      address: frontendVenue.address,
      city: frontendVenue.city,
      country: frontendVenue.country,
      timezone: frontendVenue.timezone,
      geoLat: frontendVenue.geoLat,
      geoLng: frontendVenue.geoLng,
      capacity: frontendVenue.capacity,
      contactEmail: frontendVenue.contactEmail,
      contactPhone: frontendVenue.contactPhone,
      amenities: frontendVenue.amenities,
      images: frontendVenue.images,
      createdAt: frontendVenue.createdAt,
      updatedAt: frontendVenue.updatedAt,
    );
  }

  backend.EventCategory _convertFrontendCategoryToBackend(
      EventCategory frontendCategory) {
    switch (frontendCategory) {
      case EventCategory.concert:
        return backend.EventCategory.concert;
      case EventCategory.hackathon:
        return backend.EventCategory.hackathon;
      case EventCategory.conference:
        return backend.EventCategory.conference;
      case EventCategory.workshop:
        return backend.EventCategory.workshop;
      case EventCategory.meetup:
        return backend.EventCategory.meetup;
      case EventCategory.sports:
        return backend.EventCategory.sports;
      case EventCategory.festival:
        return backend.EventCategory.festival;
      case EventCategory.other:
        return backend.EventCategory.other;
    }
  }

  Future<bool> _updateProfile(
      String? username, String? email, String? phone, String? avatar) async {
    if (_currentUser == null) return false;

    try {
      // Update user in backend
      final success = await _authController.updateProfile(
        username: username,
        email: email,
        phone: phone,
        avatar: avatar,
      );

      if (success) {
        // Update local user data
        final updatedUser = _currentUser!.copyWith(
          name: username ?? _currentUser!.name,
          email: email ?? _currentUser!.email,
          phone: phone ?? _currentUser!.phone,
          avatar: avatar ?? _currentUser!.avatar,
        );

        setState(() {
          _currentUser = updatedUser;
          // Update user in users list
          final userIndex = _users.indexWhere((u) => u.id == _currentUser!.id);
          if (userIndex != -1) {
            _users[userIndex] = updatedUser;
          }
        });

        return true;
      }
      return false;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppState(
      currentUser: _currentUser,
      users: _users,
      events: _events,
      venues: _venues,
      reviews: _reviews,
      tickets: _tickets,
      payments: _payments,
      authController: _authController,
      dataController: _dataController,
      setCurrentUser: _setCurrentUser,
      addUser: _addUser,
      addReview: _addReview,
      addTicket: _addTicket,
      addPayment: _addPayment,
      addEvent: _addEvent,
      updateEvent: _updateEvent,
      deleteEvent: _deleteEvent,
      addVenue: _addVenue,
      updateVenue: _updateVenue,
      deleteVenue: _deleteVenue,
      updateProfile: _updateProfile,
      child: widget.child,
    );
  }
}
