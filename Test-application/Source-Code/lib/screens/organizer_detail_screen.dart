import 'package:flutter/material.dart';

import '../models/organizer.dart';
import '../state/workiva_store.dart';
import '../widgets/status_badge.dart';
import 'workshop_detail_screen.dart';

class OrganizerDetailScreen extends StatelessWidget {
  const OrganizerDetailScreen({
    super.key,
    required this.store,
    required this.organizerId,
  });

  final WorkivaStore store;
  final String organizerId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final org = store.organizerById(organizerId);
        if (org == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Organizer Details')),
            body: const Center(child: Text('Organizer not found.')),
          );
        }

        final workshops = store.workshopsForOrganizer(org.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(org.name),
            actions: [
              IconButton(
                tooltip: 'Edit organizer',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _showEditDialog(context, org),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            child: Text(
                              org.name.substring(0, 1),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  org.name,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  org.specialty,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (org.bio.isNotEmpty) ...[
                        Text(org.bio),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 18),
                          const SizedBox(width: 8),
                          Expanded(child: Text(org.neighbourhoodArea)),
                        ],
                      ),
                      if (org.phone.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.phone_outlined, size: 18),
                            const SizedBox(width: 8),
                            Text(org.phone),
                          ],
                        ),
                      ],
                      if (org.email.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.email_outlined, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(org.email)),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Coordinated Workshops (${workshops.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (workshops.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No workshops assigned to this organizer yet.'),
                  ),
                )
              else
                ...workshops.map(
                  (ws) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(ws.title),
                      subtitle: Text('${ws.category} • ${ws.location}'),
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
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showEditDialog(BuildContext context, Organizer org) async {
    final nameCtrl = TextEditingController(text: org.name);
    final specialtyCtrl = TextEditingController(text: org.specialty);
    final areaCtrl = TextEditingController(text: org.neighbourhoodArea);
    final phoneCtrl = TextEditingController(text: org.phone);
    final emailCtrl = TextEditingController(text: org.email);
    final bioCtrl = TextEditingController(text: org.bio);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Organizer'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              TextField(
                controller: specialtyCtrl,
                decoration: const InputDecoration(labelText: 'Specialty'),
              ),
              TextField(
                controller: areaCtrl,
                decoration:
                    const InputDecoration(labelText: 'Neighbourhood Area'),
              ),
              TextField(
                controller: phoneCtrl,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: bioCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
            ],
          ),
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

    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      await store.upsertOrganizer(
        org.copyWith(
          name: nameCtrl.text.trim(),
          specialty: specialtyCtrl.text.trim(),
          neighbourhoodArea: areaCtrl.text.trim(),
          phone: phoneCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          bio: bioCtrl.text.trim(),
        ),
      );
    }
  }
}
