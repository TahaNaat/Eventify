import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event.dart';
import '../theme/app_theme.dart';
import '../widgets/eventify_logo.dart';
import '../widgets/safe_image.dart';
import '../main.dart';
import '../router.dart';

class EventsManagerPage extends StatefulWidget {
  const EventsManagerPage({super.key});

  @override
  State<EventsManagerPage> createState() => _EventsManagerPageState();
}

class _EventsManagerPageState extends State<EventsManagerPage> {
  String? _eventToDelete;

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
                                          'Manage Events',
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
                                            context, AppRouter.createEvent),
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
                                    'Create, edit, and delete events',
                                    style: AppTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Events List
                      ...appState.events.map((event) {
                        final venue = appState.venues
                            .firstWhereOrNull((v) => v.id == event.venueId);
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
                                    // Event Image
                                    SafeImage(
                                      imageUrl: event.imageUrl,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      borderRadius: BorderRadius.circular(8),
                                      errorWidget: const Icon(
                                        Icons.event,
                                        color: AppTheme.violetPrimary,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 16),

                                    // Event Details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            event.title,
                                            style: AppTheme.heading3,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            DateFormat('MMM dd, yyyy • h:mm a')
                                                .format(event.date),
                                            style: AppTheme.bodyMedium.copyWith(
                                              color: AppTheme.violetPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            event.location,
                                            style: AppTheme.bodyMedium,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (venue != null) ...[
                                            const SizedBox(height: 4),
                                            Text(
                                              venue.name,
                                              style: AppTheme.caption,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: _getCategoryColor(
                                                          event.category)
                                                      .withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  _getCategoryLabel(
                                                      event.category),
                                                  style:
                                                      AppTheme.caption.copyWith(
                                                    color: _getCategoryColor(
                                                        event.category),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                '\$${event.price.toStringAsFixed(2)}',
                                                style:
                                                    AppTheme.heading3.copyWith(
                                                  color: AppTheme.violetPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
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
                                          AppRouter.editEvent,
                                          arguments: event,
                                        ),
                                        icon: const Icon(Icons.edit, size: 16),
                                        label: const Text('Edit'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _showDeleteDialog(event.id),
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

  void _showDeleteDialog(String eventId) {
    setState(() {
      _eventToDelete = eventId;
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Event'),
          content: const Text(
              'Are you sure you want to delete this event? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _eventToDelete = null;
                });
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final appState = AppState.of(context);
                if (appState != null && _eventToDelete != null) {
                  appState.deleteEvent(_eventToDelete!);
                }
                setState(() {
                  _eventToDelete = null;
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

  Color _getCategoryColor(EventCategory category) {
    switch (category) {
      case EventCategory.conference:
        return Colors.blue;
      case EventCategory.workshop:
        return Colors.green;
      case EventCategory.meetup:
        return Colors.orange;
      case EventCategory.festival:
        return Colors.purple;
      case EventCategory.sports:
        return Colors.red;
      case EventCategory.concert:
        return Colors.pink;
      case EventCategory.hackathon:
        return Colors.indigo;
      case EventCategory.other:
        return Colors.amber;
    }
  }

  String _getCategoryLabel(EventCategory category) {
    switch (category) {
      case EventCategory.conference:
        return 'Conference';
      case EventCategory.workshop:
        return 'Workshop';
      case EventCategory.meetup:
        return 'Meetup';
      case EventCategory.festival:
        return 'Festival';
      case EventCategory.sports:
        return 'Sports';
      case EventCategory.concert:
        return 'Concert';
      case EventCategory.hackathon:
        return 'Hackathon';
      case EventCategory.other:
        return 'Other';
    }
  }
}

extension ListExtension<T> on List<T> {
  T? firstWhereOrNull(bool Function(T element) test) {
    for (var element in this) {
      if (test(element)) {
        return element;
      }
    }
    return null;
  }
}
