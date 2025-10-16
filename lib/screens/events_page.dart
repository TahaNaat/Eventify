import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../router.dart';
import '../main.dart';
import '../widgets/event_card.dart';

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null || appState.currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = appState.currentUser!;

    bool canUserReview(String eventId) {
      return user.eventsAttended.contains(eventId);
    }

    bool hasUserReviewed(String eventId) {
      return appState.reviews.any(
        (r) => r.eventId == eventId && r.attendeeId == user.id,
      );
    }

    bool hasUserTicket(String eventId) {
      return appState.tickets.any(
        (t) => t.eventId == eventId && t.userId == user.id,
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('All Events')),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppTheme.primaryGradient.createShader(bounds),
                      child: Text(
                        'All Events',
                        style: AppTheme.heading2.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Browse all available events and leave reviews for events you\'ve attended',
                      style: AppTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...appState.events.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: EventCard(
                  event: event,
                  canReview: canUserReview(event.id),
                  hasReviewed: hasUserReviewed(event.id),
                  hasTicket: hasUserTicket(event.id),
                  onReview: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.reviewForm,
                      arguments: {'eventId': event.id},
                    );
                  },
                  onViewReviews: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.reviewsList,
                      arguments: {'eventId': event.id},
                    );
                  },
                  onViewDetails: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.eventDetails,
                      arguments: {'eventId': event.id},
                    );
                  },
                  onBuyTicket: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.payment,
                      arguments: {'eventId': event.id},
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 1,
        selectedItemColor: AppTheme.violetPrimary,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).pushReplacementNamed(AppRouter.home);
              break;
            case 1:
              break;
            case 2:
              Navigator.of(context).pushReplacementNamed(AppRouter.venues);
              break;
            case 3:
              Navigator.of(context).pushReplacementNamed(AppRouter.tickets);
              break;
            case 4:
              Navigator.of(context).pushReplacementNamed(AppRouter.profile);
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.event), label: 'Events'),
          BottomNavigationBarItem(icon: Icon(Icons.business), label: 'Venues'),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number),
            label: 'Tickets',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

