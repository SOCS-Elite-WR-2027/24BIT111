import 'package:flutter/material.dart';

import '../models/workshop.dart';
import '../state/workiva_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import 'workshop_detail_screen.dart';
import 'workshop_form_screen.dart';

class WorkshopsScreen extends StatefulWidget {
  const WorkshopsScreen({super.key, required this.store});

  final WorkivaStore store;

  @override
  State<WorkshopsScreen> createState() => _WorkshopsScreenState();
}

class _WorkshopsScreenState extends State<WorkshopsScreen> {
  String _query = '';
  WorkshopStatus? _selectedStatus;

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final filtered = widget.store.workshops.where((ws) {
            final matchesStatus =
                _selectedStatus == null || ws.status == _selectedStatus;
            final q = _query.trim().toLowerCase();
            final orgName =
                widget.store.organizerById(ws.organizerId)?.name.toLowerCase() ??
                    '';
            final matchesQuery = q.isEmpty ||
                ws.title.toLowerCase().contains(q) ||
                ws.category.toLowerCase().contains(q) ||
                ws.location.toLowerCase().contains(q) ||
                orgName.contains(q);
            return matchesStatus && matchesQuery;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search workshops, locations, or organizers...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (val) => setState(() => _query = val),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All'),
                        selected: _selectedStatus == null,
                        onSelected: (_) =>
                            setState(() => _selectedStatus = null),
                      ),
                    ),
                    ...WorkshopStatus.values.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(status.label),
                          selected: _selectedStatus == status,
                          onSelected: (_) => setState(() {
                            _selectedStatus =
                                _selectedStatus == status ? null : status;
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyState(
                        icon: Icons.event_busy,
                        title: 'No matching workshops',
                        subtitle:
                            'Try clearing filters or add a new neighbourhood workshop.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final ws = filtered[index];
                          final org =
                              widget.store.organizerById(ws.organizerId);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      ws.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(status: ws.status),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  '${ws.category} • ${org?.name ?? 'Unassigned'}\n'
                                  '${_formatDate(ws.scheduledAt)} • ${ws.location} • ${ws.participantCount} attendees',
                                ),
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => WorkshopDetailScreen(
                                      store: widget.store,
                                      workshopId: ws.id,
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
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => WorkshopFormScreen(store: widget.store),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Workshop'),
      ),
    );
  }
}
