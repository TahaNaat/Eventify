import 'package:flutter/material.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/auth_login_page.dart';
import 'screens/auth_signup_page.dart';
import 'screens/home_page.dart';
import 'screens/events_page.dart';
import 'screens/event_details_page.dart';
import 'screens/review_form_page.dart';
import 'screens/reviews_list_page.dart';
import 'screens/venues_page.dart';
import 'screens/venue_details_page.dart';
import 'screens/tickets_page.dart';
import 'screens/payment_checkout_page.dart';
import 'screens/user_profile_page.dart';
import 'screens/events_manager_page.dart';
import 'screens/event_form_page.dart';
import 'screens/venues_manager_page.dart';
import 'screens/venue_form_page.dart';
import 'screens/profile_edit_page.dart';
import 'models/event.dart';
import 'models/venue.dart';

class AppRouter {
  static const String auth = '/auth';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';
  static const String events = '/events';
  static const String eventDetails = '/event-details';
  static const String reviewForm = '/review-form';
  static const String reviewsList = '/reviews-list';
  static const String venues = '/venues';
  static const String venueDetails = '/venue-details';
  static const String tickets = '/tickets';
  static const String payment = '/payment';
  static const String profile = '/profile';
  static const String manageEvents = '/manage-events';
  static const String createEvent = '/create-event';
  static const String editEvent = '/edit-event';
  static const String manageVenues = '/manage-venues';
  static const String createVenue = '/create-venue';
  static const String editVenue = '/edit-venue';
  static const String editProfile = '/edit-profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case auth:
        return MaterialPageRoute(builder: (_) => const AuthScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const AuthLoginPage());
      case signup:
        return MaterialPageRoute(builder: (_) => const AuthSignUpPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case events:
        return MaterialPageRoute(builder: (_) => const EventsPage());
      case eventDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => EventDetailsPage(eventId: args?['eventId'] as String),
        );
      case reviewForm:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ReviewFormPage(eventId: args?['eventId'] as String),
        );
      case reviewsList:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ReviewsListPage(eventId: args?['eventId'] as String),
        );
      case venues:
        return MaterialPageRoute(builder: (_) => const VenuesPage());
      case venueDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => VenueDetailsPage(venueId: args?['venueId'] as String),
        );
      case tickets:
        return MaterialPageRoute(builder: (_) => const TicketsPage());
      case payment:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) =>
              PaymentCheckoutPage(eventId: args?['eventId'] as String),
        );
      case profile:
        return MaterialPageRoute(builder: (_) => const UserProfilePage());
      case manageEvents:
        return MaterialPageRoute(builder: (_) => const EventsManagerPage());
      case createEvent:
        return MaterialPageRoute(builder: (_) => const EventFormPage());
      case editEvent:
        final event = settings.arguments as Event?;
        return MaterialPageRoute(
          builder: (_) => EventFormPage(event: event),
        );
      case manageVenues:
        return MaterialPageRoute(builder: (_) => const VenuesManagerPage());
      case createVenue:
        return MaterialPageRoute(builder: (_) => const VenueFormPage());
      case editVenue:
        final venue = settings.arguments as Venue?;
        return MaterialPageRoute(
          builder: (_) => VenueFormPage(venue: venue),
        );
      case editProfile:
        return MaterialPageRoute(builder: (_) => const ProfileEditPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
