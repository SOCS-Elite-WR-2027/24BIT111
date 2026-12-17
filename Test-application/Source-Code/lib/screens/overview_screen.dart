import 'package:flutter/material.dart';

import '../models/workshop.dart';
import '../state/workiva_store.dart';
import '../widgets/status_badge.dart';
import 'workshop_detail_screen.dart';
import 'workshop_form_screen.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({
    super.key,
    required this.store,
    required this.onNavigateTab,
  });

  final WorkivaStore store;
  final ValueChanged<int> onNavigateTab;

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} • $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final upcoming = store.workshops
            .where((w) =>
                w.status == WorkshopStatus.planned ||
                w.status == WorkshopStatus.active)
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

        final pendingFollowUps =
            store.followUps.where((f) => !f.isResolved).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Neighbourhood Workshop Hub',
                      style: textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Coordinate local organizers, track workshop progress, and resolve community needs.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    WorkshopFormScreen(store: store),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('New Workshop'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => onNavigateTab(2),
                          icon: const Icon(Icons.groups_outlined),
                          label: Text(
                            '${store.organizers.length} Organizers',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Current Status', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.1,
              children: [
                _SummaryTile(
                  label: 'Planned',
                  count: store.countByStatus(WorkshopStatus.planned),
                  icon: Icons.schedule,
                  color: scheme.secondaryContainer,
                  onTap: () => onNavigateTab(1),
                ),
                _SummaryTile(
                  label: 'Active',
                  count: store.countByStatus(WorkshopStatus.active),
                  icon: Icons.play_circle_outline,
                  color: scheme.primaryContainer,
                  onTap: () => onNavigateTab(1),
                ),
                _SummaryTile(
                  label: 'Needs Follow-up',
                  count: store.countByStatus(WorkshopStatus.needsFollowUp),
                  icon: Icons.priority_high,
                  color: scheme.errorContainer,
                  onTap: () => onNavigateTab(1),
                ),
                _SummaryTile(
                  label: 'Pending Tasks',
                  count: store.pendingFollowUpsCount,
                  icon: Icons.checklist,
                  color: scheme.tertiaryContainer,
                  onTap: () => onNavigateTab(3),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Upcoming & Active', style: textTheme.titleMedium),
                TextButton(
                  onPressed: () => onNavigateTab(1),
                  child: const Text('See all'),
                ),
              ],
            ),
            if (upcoming.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No upcoming or active workshops yet.'),
                ),
              )
            else
              ...upcoming.take(3).map((ws) {
                final org = store.organizerById(ws.organizerId);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(ws.title),
                    subtitle: Text(
                      '${org?.name ?? 'Unassigned'} • ${_formatDate(ws.scheduledAt)}\n${ws.location}',
                    ),
                    isThreeLine: true,
                    trailing: StatusBadge(status: ws.status),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkshopDetailScreen(
                            store: store,
                            workshopId: ws.id,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Community Follow-ups', style: textTheme.titleMedium),
                TextButton(
                  onPressed: () => onNavigateTab(3),
                  child: const Text('Manage'),
                ),
              ],
            ),
            if (pendingFollowUps.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('All community follow-ups are resolved!'),
                ),
              )
            else
              ...pendingFollowUps.take(3).map((item) {
                final ws = store.workshopById(item.workshopId);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    value: item.isResolved,
                    onChanged: (_) => store.toggleFollowUpResolved(item.id),
                    title: Text(item.title),
                    subtitle: Text(
                      '${ws?.title ?? 'General'} • Assigned to ${item.assigneeName}',
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      color: color,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium,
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
}
