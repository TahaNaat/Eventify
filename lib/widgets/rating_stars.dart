import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class RatingStars extends StatefulWidget {
  final int value;
  final Function(int)? onChange;
  final bool readonly;
  final double size;

  const RatingStars({
    super.key,
    required this.value,
    this.onChange,
    this.readonly = false,
    this.size = 24,
  });

  @override
  State<RatingStars> createState() => _RatingStarsState();
}

class _RatingStarsState extends State<RatingStars> {
  int? _hoverValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final rating = index + 1;
        final displayValue = _hoverValue ?? widget.value;
        final isFilled = rating <= displayValue;

        return MouseRegion(
          onEnter: widget.readonly
              ? null
              : (_) {
                  setState(() => _hoverValue = rating);
                },
          onExit: widget.readonly
              ? null
              : (_) {
                  setState(() => _hoverValue = null);
                },
          child: GestureDetector(
            onTap: widget.readonly || widget.onChange == null
                ? null
                : () => widget.onChange!(rating),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                isFilled ? Icons.star : Icons.star_border,
                size: widget.size,
                color: isFilled
                    ? Colors.amber
                    : AppTheme.violetPrimary.withOpacity(0.3),
              ),
            ),
          ),
        );
      }),
    );
  }
}

