import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import '../models/user.dart';
import '../widgets/rating_stars.dart';

class ReviewsListPage extends StatelessWidget {
  final String eventId;

  const ReviewsListPage({super.key, required this.eventId});

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final event = appState.events.firstWhere((e) => e.id == eventId);
    final reviews =
        appState.reviews.where((r) => r.eventId == eventId).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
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
                        event.title,
                        style: AppTheme.heading2.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(event.description, style: AppTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (reviews.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.rate_review_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No reviews yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Be the first to review this event!',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...reviews.map((review) {
                // Try to find the reviewer in the users list
                User? reviewer;
                try {
                  reviewer = appState.users.firstWhere(
                    (u) => u.id == review.attendeeId,
                  );
                } catch (e) {
                  // If user not found in users list, use current user if it matches
                  if (appState.currentUser?.id == review.attendeeId) {
                    reviewer = appState.currentUser!;
                  } else {
                    // Fallback to a default user
                    reviewer = User(
                      id: review.attendeeId,
                      name: 'Anonymous User',
                      email: 'anonymous@example.com',
                      avatar: null,
                      phone: null,
                      createdAt: DateTime.now(),
                      eventsAttended: [],
                      ticketIds: [],
                    );
                  }
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundImage: reviewer.avatar != null
                                  ? NetworkImage(reviewer.avatar!)
                                  : null,
                              child: reviewer.avatar == null
                                  ? Text(
                                      reviewer.name
                                          .substring(0, 1)
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    reviewer.name,
                                    style: AppTheme.bodyLarge.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    DateFormat(
                                      'MMM d, yyyy',
                                    ).format(review.createdAt),
                                    style: AppTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        RatingStars(
                          value: review.rating,
                          readonly: true,
                          size: 20,
                        ),
                        if (review.comment != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.violet50,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              review.comment!,
                              style: AppTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
