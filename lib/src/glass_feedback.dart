import 'package:flutter/material.dart';

import 'glass_primitives.dart';
import 'glass_surface.dart';

/// A progress line on an inset glass track.
class GlassProgressBar extends StatelessWidget {
  const GlassProgressBar({super.key, required this.value, this.label});

  final double value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GlassInset(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(label!, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value.clamp(0, 1),
              minHeight: 6,
              backgroundColor: cs.onSurface.withValues(alpha: 0.11),
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// A translucent progress spinner with a subtle circular rim.
class GlassSpinner extends StatelessWidget {
  const GlassSpinner({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: GlassSurface.floating(
      borderRadius: BorderRadius.circular(size / 2),
      child: Padding(
        padding: EdgeInsets.all(size * 0.25),
        child: const CircularProgressIndicator(strokeWidth: 2.5),
      ),
    ),
  );
}

/// A highlighted status message that stays readable in light and dark themes.
class GlassStatusBanner extends StatelessWidget {
  const GlassStatusBanner({
    super.key,
    required this.message,
    required this.icon,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => GlassInset(
    selected: true,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ],
    ),
  );
}

/// Shows a floating glass snackbar and returns its controller.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showGlassSnackBar(
  BuildContext context,
  String message, {
  IconData? icon,
}) => ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    elevation: 0,
    padding: EdgeInsets.zero,
    content: GlassSurface.floating(
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);
