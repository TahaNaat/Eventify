import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../main.dart';
import '../models/review.dart';
import '../widgets/rating_stars.dart';

class ReviewFormPage extends StatefulWidget {
  final String eventId;

  const ReviewFormPage({super.key, required this.eventId});

  @override
  State<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends State<ReviewFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  int _rating = 0;
  bool _submitted = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _handleSubmit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a rating')));
      return;
    }

    final appState = AppState.of(context);
    if (appState == null || appState.currentUser == null) return;

    try {
      final newReview = Review(
        id: 'rev-${DateTime.now().millisecondsSinceEpoch}',
        eventId: widget.eventId,
        attendeeId: appState.currentUser!.id,
        rating: _rating,
        comment:
            _commentController.text.isNotEmpty ? _commentController.text : null,
        createdAt: DateTime.now(),
      );

      // Add to backend database
      appState.addReview(newReview);

      setState(() {
        _submitted = true;
      });

      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getRatingLabel() {
    switch (_rating) {
      case 5:
        return 'Excellent!';
      case 4:
        return 'Great!';
      case 3:
        return 'Good';
      case 2:
        return 'Fair';
      case 1:
        return 'Poor';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final event = appState.events.firstWhere((e) => e.id == widget.eventId);

    if (_submitted) {
      return Scaffold(
        appBar: AppBar(title: const Text('Review Event')),
        body: Container(
          decoration: AppTheme.gradientBackground,
          child: Center(
            child: Card(
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.green, Colors.greenAccent],
                        ),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Thank you for your review!',
                      style: AppTheme.heading2.copyWith(
                        color: AppTheme.violetPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your feedback helps us improve future events.',
                      style: AppTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Review Event')),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Review Event',
                      style: AppTheme.heading2.copyWith(
                        color: AppTheme.violetPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(event.title, style: AppTheme.bodyMedium),
                    const SizedBox(height: 32),
                    Text(
                      'Rating *',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.violet50, AppTheme.purple50],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: RatingStars(
                          value: _rating,
                          onChange: (rating) {
                            setState(() {
                              _rating = rating;
                            });
                          },
                          size: 40,
                        ),
                      ),
                    ),
                    if (_rating > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Center(
                          child: Text(
                            _getRatingLabel(),
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.violetPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      'Comment (optional)',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                        hintText: 'Share your experience at this event...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 5,
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _handleSubmit,
                        icon: const Icon(Icons.send),
                        label: const Text('Submit Review'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
