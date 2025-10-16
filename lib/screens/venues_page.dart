import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../router.dart';
import '../main.dart';
import '../widgets/venue_card.dart';

class VenuesPage extends StatelessWidget {
  const VenuesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    int getVenueEventCount(String venueId) {
      return appState.events.where((e) => e.venueId == venueId).length;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Venues')),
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
                        'Venues',
                        style: AppTheme.heading2.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Explore venues where amazing events take place',
                      style: AppTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 1.3,
                mainAxisSpacing: 16,
              ),
              itemCount: appState.venues.length,
              itemBuilder: (context, index) {
                final venue = appState.venues[index];
                return VenueCard(
                  venue: venue,
                  eventCount: getVenueEventCount(venue.id),
                  onViewDetails: () {
                    Navigator.of(context).pushNamed(
                      AppRouter.venueDetails,
                      arguments: {'venueId': venue.id},
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 2,
        selectedItemColor: AppTheme.violetPrimary,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.of(context).pushReplacementNamed(AppRouter.home);
              break;
            case 1:
              Navigator.of(context).pushReplacementNamed(AppRouter.events);
              break;
            case 2:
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


