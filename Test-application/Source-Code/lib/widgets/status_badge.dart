import 'package:flutter/material.dart';
import '../models/workshop.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final WorkshopStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final (Color bg, Color fg, IconData icon) = switch (status) {
      WorkshopStatus.planned => (
          scheme.secondaryContainer,
          scheme.onSecondaryContainer,
          Icons.schedule,
        ),
      WorkshopStatus.active => (
          scheme.primaryContainer,
          scheme.onPrimaryContainer,
          Icons.play_circle_outline,
        ),
      WorkshopStatus.completed => (
          Colors.green.withValues(alpha: 0.16),
          Colors.green.shade800,
          Icons.check_circle_outline,
        ),
      WorkshopStatus.needsFollowUp => (
          scheme.errorContainer,
          scheme.onErrorContainer,
          Icons.priority_high,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
