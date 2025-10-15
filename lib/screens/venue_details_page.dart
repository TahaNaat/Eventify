import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/safe_image.dart';
import '../router.dart';
import '../main.dart';

class VenueDetailsPage extends StatelessWidget {
  final String venueId;

  const VenueDetailsPage({super.key, required this.venueId});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final venue = appState.venues.firstWhere((v) => v.id == venueId);
    final upcomingEvents =
        appState.events.where((e) => e.venueId == venueId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Venue Details')),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (venue.images.isNotEmpty)
                SafeImage(
                  imageUrl: venue.images.first,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorWidget: const Icon(
                    Icons.business,
                    size: 100,
                    color: AppTheme.violetPrimary,
                  ),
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
                            Text(
                              venue.name,
                              style: AppTheme.heading2.copyWith(
                                color: AppTheme.violetPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 18,
                                  color: AppTheme.violetPrimary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${venue.address}, ${venue.city}, ${venue.country}',
                                    style: AppTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInfoItem(
                                    'Capacity',
                                    '${venue.capacity} people',
                                    Icons.people,
                                    AppTheme.violetPrimary,
                                  ),
                                ),
                                Expanded(
                                  child: _buildInfoItem(
                                    'Timezone',
                                    venue.timezone.split('/').last,
                                    Icons.access_time,
                                    AppTheme.purpleSecondary,
                                  ),
                                ),
                              ],
                            ),
                            if (venue.contactEmail != null ||
                                venue.contactPhone != null) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 16),
                              if (venue.contactEmail != null)
                                _buildInfoItem(
                                  'Email',
                                  venue.contactEmail!,
                                  Icons.email,
                                  AppTheme.violetPrimary,
                                ),
                              if (venue.contactPhone != null) ...[
                                const SizedBox(height: 8),
                                _buildInfoItem(
                                  'Phone',
                                  venue.contactPhone!,
                                  Icons.phone,
                                  AppTheme.purpleSecondary,
                                ),
                              ],
                            ],
                            if (venue.amenities.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 16),
                              Text(
                                'Amenities',
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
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
                    if (upcomingEvents.isNotEmpty) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Upcoming Events', style: AppTheme.heading3),
                              const SizedBox(height: 16),
                              ...upcomingEvents.map(
                                (event) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.of(context).pushNamed(
                                        AppRouter.eventDetails,
                                        arguments: {'eventId': event.id},
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppTheme.violet50,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          if (event.imageUrl != null)
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: SafeImage(
                                                imageUrl: event.imageUrl,
                                                width: 60,
                                                height: 60,
                                                fit: BoxFit.cover,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                errorWidget: const Icon(
                                                  Icons.event,
                                                  color: AppTheme.violetPrimary,
                                                ),
                                              ),
                                            ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  event.title,
                                                  style: AppTheme.bodyLarge
                                                      .copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  DateFormat(
                                                    'MMM d, yyyy',
                                                  ).format(event.date),
                                                  style: AppTheme.bodyMedium,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  event.price == 0
                                                      ? 'Free'
                                                      : '\$${event.price.toStringAsFixed(0)}',
                                                  style: AppTheme.bodyMedium
                                                      .copyWith(
                                                    color:
                                                        AppTheme.violetPrimary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.chevron_right,
                                            color: AppTheme.violetPrimary,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text('No upcoming events at this venue'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.bodyMedium),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                value,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
