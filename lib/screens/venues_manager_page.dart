import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/eventify_logo.dart';
import '../widgets/safe_image.dart';
import '../main.dart';
import '../router.dart';

class VenuesManagerPage extends StatefulWidget {
  const VenuesManagerPage({super.key});

  @override
  State<VenuesManagerPage> createState() => _VenuesManagerPageState();
}

class _VenuesManagerPageState extends State<VenuesManagerPage> {
  String? _venueToDelete;

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null)
      return const Scaffold(
          body: Center(child: Text('Error: App state not found')));

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.gradientBackground.gradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back,
                          color: AppTheme.violetPrimary),
                    ),
                    const Expanded(
                      child: Center(
                        child: EventifyLogo(size: 32),
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the back button
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Card
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Manage Venues',
                                          style: AppTheme.heading2.copyWith(
                                            foreground: Paint()
                                              ..shader = AppTheme
                                                  .primaryGradient
                                                  .createShader(
                                                const Rect.fromLTWH(
                                                    0, 0, 200, 70),
                                              ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton.icon(
                                        onPressed: () => Navigator.pushNamed(
                                            context, AppRouter.createVenue),
                                        icon: const Icon(Icons.add, size: 16),
                                        label: const Text('Create',
                                            style: TextStyle(fontSize: 12)),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Create, edit, and delete venues',
                                    style: AppTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Venues List
                      ...appState.venues.map((venue) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Venue Image
                                    SafeImage(
                                      imageUrl: venue.images.isNotEmpty
                                          ? venue.images.first
                                          : null,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      borderRadius: BorderRadius.circular(8),
                                      errorWidget: const Icon(
                                        Icons.business,
                                        color: AppTheme.violetPrimary,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    // Venue Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            venue.name,
                                            style: AppTheme.heading3,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              const Icon(
                                                Icons.location_on,
                                                size: 16,
                                                color: AppTheme.violetPrimary,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  '${venue.address}, ${venue.city}',
                                                  style: AppTheme.bodyMedium,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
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
                                                'Capacity: ${venue.capacity}',
                                                style: AppTheme.bodyMedium,
                                              ),
                                            ],
                                          ),
                                          if (venue.contactEmail != null) ...[
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.email,
                                                  size: 16,
                                                  color: AppTheme.violetPrimary,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    venue.contactEmail!,
                                                    style: AppTheme.caption,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                          const SizedBox(height: 8),
                                          if (venue.amenities.isNotEmpty) ...[
                                            Wrap(
                                              spacing: 4,
                                              runSpacing: 4,
                                              children: venue.amenities
                                                  .take(3)
                                                  .map((amenity) {
                                                return Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: AppTheme.violet100,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12),
                                                  ),
                                                  child: Text(
                                                    amenity,
                                                    style: AppTheme.caption
                                                        .copyWith(
                                                      color: AppTheme
                                                          .violetPrimary,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                            if (venue.amenities.length > 3) ...[
                                              const SizedBox(width: 4),
                                              Text(
                                                '+${venue.amenities.length - 3} more',
                                                style:
                                                    AppTheme.caption.copyWith(
                                                  color: AppTheme.violetPrimary,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                // Action Buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          AppRouter.editVenue,
                                          arguments: venue,
                                        ),
                                        icon: const Icon(Icons.edit, size: 16),
                                        label: const Text('Edit'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _showDeleteDialog(venue.id),
                                        icon:
                                            const Icon(Icons.delete, size: 16),
                                        label: const Text('Delete'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          side: const BorderSide(
                                              color: Colors.red),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(String venueId) {
    setState(() {
      _venueToDelete = venueId;
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Venue'),
          content: const Text(
              'Are you sure you want to delete this venue? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _venueToDelete = null;
                });
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final appState = AppState.of(context);
                if (appState != null && _venueToDelete != null) {
                  appState.deleteVenue(_venueToDelete!);
                }
                setState(() {
                  _venueToDelete = null;
                });
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}
