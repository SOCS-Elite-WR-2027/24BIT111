import 'package:flutter/material.dart';

import '../models/organizer.dart';
import '../state/workiva_store.dart';
import '../widgets/empty_state.dart';
import 'organizer_detail_screen.dart';

class OrganizersScreen extends StatefulWidget {
  const OrganizersScreen({super.key, required this.store});

  final WorkivaStore store;

  @override
  State<OrganizersScreen> createState() => _OrganizersScreenState();
}

class _OrganizersScreenState extends State<OrganizersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final q = _query.trim().toLowerCase();
          final filtered = widget.store.organizers.where((org) {
            return q.isEmpty ||
                org.name.toLowerCase().contains(q) ||
                org.specialty.toLowerCase().contains(q) ||
                org.neighbourhoodArea.toLowerCase().contains(q);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search organizers, specialties, or areas...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (val) => setState(() => _query = val),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.person_search,
                        title: 'No organizers found',
                        subtitle:
                            'Try another keyword or add a neighbourhood organizer.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final org = filtered[index];
                          final count = widget.store
                              .workshopsForOrganizer(org.id)
                              .length;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              leading: CircleAvatar(
                                child: Text(org.name.substring(0, 1)),
                              ),
                              title: Text(
                                org.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${org.specialty}\n${org.neighbourhoodArea} • $count workshop${count == 1 ? '' : 's'}',
                              ),
                              isThreeLine: true,
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => OrganizerDetailScreen(
                                      store: widget.store,
                                      organizerId: org.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showOrganizerDialog(context),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Organizer'),
      ),
    );
  }

  Future<void> _showOrganizerDialog(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final areaCtrl = TextEditingController();
    final specialtyCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final bioCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Neighbourhood Organizer'),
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
                decoration: const InputDecoration(labelText: 'Short Bio'),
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
      await widget.store.upsertOrganizer(
        Organizer(
          id: 'org-${DateTime.now().millisecondsSinceEpoch}',
          name: nameCtrl.text.trim(),
          phone: phoneCtrl.text.trim(),
          email: emailCtrl.text.trim(),
          neighbourhoodArea: areaCtrl.text.trim().isEmpty
              ? 'Local Neighbourhood'
              : areaCtrl.text.trim(),
          specialty: specialtyCtrl.text.trim().isEmpty
              ? 'Community Workshops'
              : specialtyCtrl.text.trim(),
          bio: bioCtrl.text.trim(),
        ),
      );
    }
  }
}
