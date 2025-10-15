import 'package:flutter/material.dart';
import '../models/venue.dart';
import '../theme/app_theme.dart';
import 'safe_image.dart';

class VenueCard extends StatelessWidget {
  final Venue venue;
  final int eventCount;
  final VoidCallback onViewDetails;

  const VenueCard({
    super.key,
    required this.venue,
    required this.eventCount,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onViewDetails,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SafeImage(
              imageUrl: venue.images.isNotEmpty ? venue.images.first : null,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: const Icon(
                Icons.business,
                size: 64,
                color: AppTheme.violetPrimary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    venue.name,
                    style: AppTheme.heading3.copyWith(fontSize: 16),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 14,
                        color: AppTheme.violetPrimary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${venue.city}, ${venue.country}',
                          style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.people,
                        size: 14,
                        color: AppTheme.purpleSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Capacity: ${venue.capacity}',
                        style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.violet100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$eventCount events',
                      style: const TextStyle(
                        color: AppTheme.violetPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
