import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EventifyLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool lightVariant;

  const EventifyLogo({
    super.key,
    this.size = 40,
    this.showText = true,
    this.lightVariant = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.event_available,
            color: Colors.white,
            size: size * 0.6,
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 12),
          ShaderMask(
            shaderCallback: (bounds) =>
                AppTheme.primaryGradient.createShader(bounds),
            child: Text(
              'Eventify',
              style: TextStyle(
                fontSize: size * 0.6,
                fontWeight: FontWeight.bold,
                color: lightVariant ? Colors.white : Colors.black,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

