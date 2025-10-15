import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/safe_image.dart';
import '../router.dart';
import '../main.dart';

class EventDetailsPage extends StatelessWidget {
  final String eventId;

  const EventDetailsPage({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null || appState.currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final event = appState.events.firstWhere((e) => e.id == eventId);
    final venue = event.venueId != null
        ? appState.venues.firstWhere(
            (v) => v.id == event.venueId,
            orElse: () => appState.venues.first,
          )
        : null;
    final organizer = appState.users.firstWhere(
      (u) => u.id == event.organizerId,
      orElse: () => appState.users.first,
    );

    final eventReviews =
        appState.reviews.where((r) => r.eventId == eventId).toList();
    final reviewCount = eventReviews.length;
    final averageRating = reviewCount > 0
        ? eventReviews.map((r) => r.rating).reduce((a, b) => a + b) /
            reviewCount
        : 0.0;

    final hasTicket = appState.tickets.any(
      (t) => t.eventId == eventId && t.userId == appState.currentUser!.id,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Event Details')),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.imageUrl != null)
                Stack(
                  children: [
                    SafeImage(
                      imageUrl: event.imageUrl,
                      height: 300,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorWidget: const Icon(
                        Icons.image,
                        size: 100,
                        color: AppTheme.violetPrimary,
                      ),
                    ),
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 24,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              event.categoryName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            event.title,
                            style: AppTheme.heading1.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat(
                                  'EEEE, MMMM d, yyyy',
                                ).format(event.date),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  event.location,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                'About This Event',
                                style: AppTheme.heading2.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(event.description, style: AppTheme.bodyLarge),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (venue != null)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Venue Details', style: AppTheme.heading3),
                              const SizedBox(height: 12),
                              Text(
                                venue.name,
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${venue.address}, ${venue.city}, ${venue.country}',
                                style: AppTheme.bodyMedium,
                              ),
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Capacity',
                                          style: AppTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.people,
                                              size: 16,
                                              color: AppTheme.violetPrimary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${venue.capacity} people',
                                              style: AppTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Timezone',
                                          style: AppTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.access_time,
                                              size: 16,
                                              color: AppTheme.purpleSecondary,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: Text(
                                                venue.timezone,
                                                style: AppTheme.bodyMedium,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (venue.amenities.isNotEmpty) ...[
                                const SizedBox(height: 16),
                                const Divider(),
                                const SizedBox(height: 16),
                                Text('Amenities', style: AppTheme.bodyMedium),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: venue.amenities
                                      .map(
                                        (amenity) => Chip(
                                          label: Text(amenity),
                                          backgroundColor: AppTheme.violet100,
                                          labelStyle: const TextStyle(
                                            color: AppTheme.violet600,
                                          ),
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Organized By', style: AppTheme.heading3),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundImage: organizer.avatar != null
                                      ? NetworkImage(organizer.avatar!)
                                      : null,
                                  child: organizer.avatar == null
                                      ? Text(
                                          organizer.name
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 24,
                                            color: Colors.white,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      organizer.name,
                                      style: AppTheme.bodyLarge.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      organizer.email,
                                      style: AppTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (reviewCount > 0)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Reviews', style: AppTheme.heading3),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pushNamed(
                                        AppRouter.reviewsList,
                                        arguments: {'eventId': eventId},
                                      );
                                    },
                                    child: const Text('View All'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Column(
                                    children: [
                                      Text(
                                        averageRating.toStringAsFixed(1),
                                        style: AppTheme.heading1.copyWith(
                                          color: AppTheme.violetPrimary,
                                        ),
                                      ),
                                      Row(
                                        children: List.generate(
                                          5,
                                          (index) => Icon(
                                            index < averageRating.round()
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: Colors.amber,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '$reviewCount reviews',
                                        style: AppTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 24),
                                  const VerticalDivider(),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: Text(
                                      'See what attendees are saying about this event',
                                      style: AppTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (event.price == 0)
                                  Text(
                                    'Free',
                                    style: AppTheme.heading2.copyWith(
                                      color: Colors.green,
                                    ),
                                  )
                                else
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '\$${event.price.toStringAsFixed(0)}',
                                        style: AppTheme.heading2.copyWith(
                                          color: AppTheme.violetPrimary,
                                        ),
                                      ),
                                      Text(
                                        'per ticket',
                                        style: AppTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '+\$${event.price > 0 ? (event.price * 0.05).toStringAsFixed(2) : '0.00'} service fee',
                              style: AppTheme.bodyMedium,
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            if (hasTicket)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.green.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.confirmation_number,
                                      color: Colors.green.shade700,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'You have a ticket!',
                                            style: TextStyle(
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            'Check your tickets page for details',
                                            style: TextStyle(
                                              color: Colors.green.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.of(context).pushNamed(
                                      AppRouter.payment,
                                      arguments: {'eventId': eventId},
                                    );
                                  },
                                  icon: const Icon(Icons.confirmation_number),
                                  label: Text(
                                    event.price == 0
                                        ? 'Get Free Ticket'
                                        : 'Buy Ticket',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
