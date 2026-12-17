import 'package:flutter/material.dart';

import '../models/follow_up_item.dart';
import '../models/workshop.dart';
import '../state/workiva_store.dart';
import '../widgets/status_badge.dart';
import 'organizer_detail_screen.dart';
import 'workshop_form_screen.dart';

class WorkshopDetailScreen extends StatelessWidget {
  const WorkshopDetailScreen({
    super.key,
    required this.store,
    required this.workshopId,
  });

  final WorkivaStore store;
  final String workshopId;

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final ws = store.workshopById(workshopId);
        if (ws == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Workshop Details')),
            body: const Center(child: Text('Workshop not found.')),
          );
        }

        final organizer = store.organizerById(ws.organizerId);
        final followUps = store.followUpsForWorkshop(ws.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Workshop Details'),
            actions: [
              IconButton(
                tooltip: 'Edit workshop',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => WorkshopFormScreen(
                        store: store,
                        existing: ws,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      ws.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: ws.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${ws.category} • ${_formatDate(ws.scheduledAt)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'About this workshop',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(ws.description),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.place_outlined, size: 18),
                          const SizedBox(width: 6),
                          Expanded(child: Text(ws.location)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.people_outline, size: 18),
                          const SizedBox(width: 6),
                          Text('${ws.participantCount} expected participants'),
                        ],
                      ),
                      if (ws.notes.isNotEmpty) ...[
                        const Divider(height: 20),
                        Text(
                          'Coordinator Notes',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(ws.notes),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (organizer != null)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(organizer.name.substring(0, 1)),
                    ),
                    title: Text(organizer.name),
                    subtitle: Text(
                      '${organizer.specialty}\n${organizer.neighbourhoodArea}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OrganizerDetailScreen(
                            store: store,
                            organizerId: organizer.id,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                'Update Status',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: WorkshopStatus.values.map((status) {
                  return ChoiceChip(
                    label: Text(status.label),
                    selected: ws.status == status,
                    onSelected: (_) =>
                        store.updateWorkshopStatus(ws.id, status),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Follow-up Needs (${followUps.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: () => _showAddFollowUpDialog(context, ws),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Need'),
                  ),
                ],
              ),
              if (followUps.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No follow-up items recorded for this workshop.'),
                  ),
                )
              else
                ...followUps.map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: CheckboxListTile(
                      value: item.isResolved,
                      onChanged: (_) => store.toggleFollowUpResolved(item.id),
                      title: Text(item.title),
                      subtitle: Text(
                        '${item.assigneeName}${item.note.isNotEmpty ? ' • ${item.note}' : ''}',
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddFollowUpDialog(
    BuildContext context,
    Workshop ws,
  ) async {
    final titleCtrl = TextEditingController();
    final assigneeCtrl = TextEditingController(
      text: store.organizerById(ws.organizerId)?.name ?? '',
    );
    final noteCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Follow-up Need'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Action item'),
            ),
            TextField(
              controller: assigneeCtrl,
              decoration: const InputDecoration(labelText: 'Assignee'),
            ),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (created == true && titleCtrl.text.trim().isNotEmpty) {
      await store.addFollowUp(
        FollowUpItem(
          id: 'fu-${DateTime.now().millisecondsSinceEpoch}',
          workshopId: ws.id,
          title: titleCtrl.text.trim(),
          assigneeName: assigneeCtrl.text.trim().isEmpty
              ? 'Community Volunteer'
              : assigneeCtrl.text.trim(),
          dueDate: DateTime.now().add(const Duration(days: 2)),
          isResolved: false,
          note: noteCtrl.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}
