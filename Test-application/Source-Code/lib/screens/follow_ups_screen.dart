import 'package:flutter/material.dart';

import '../models/follow_up_item.dart';
import '../state/workiva_store.dart';
import '../widgets/empty_state.dart';

enum _FollowUpFilter { all, pending, resolved }

class FollowUpsScreen extends StatefulWidget {
  const FollowUpsScreen({super.key, required this.store});

  final WorkivaStore store;

  @override
  State<FollowUpsScreen> createState() => _FollowUpsScreenState();
}

class _FollowUpsScreenState extends State<FollowUpsScreen> {
  _FollowUpFilter _filter = _FollowUpFilter.all;

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final items = widget.store.followUps.where((item) {
            return switch (_filter) {
              _FollowUpFilter.all => true,
              _FollowUpFilter.pending => !item.isResolved,
              _FollowUpFilter.resolved => item.isResolved,
            };
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _filter == _FollowUpFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _FollowUpFilter.all),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(
                        'Pending (${widget.store.pendingFollowUpsCount})',
                      ),
                      selected: _filter == _FollowUpFilter.pending,
                      onSelected: (_) =>
                          setState(() => _filter = _FollowUpFilter.pending),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Resolved'),
                      selected: _filter == _FollowUpFilter.resolved,
                      onSelected: (_) =>
                          setState(() => _filter = _FollowUpFilter.resolved),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.task_alt,
                        title: 'No follow-up items',
                        subtitle:
                            'Record community needs or supplies required after a workshop.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          final ws = widget.store.workshopById(item.workshopId);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: CheckboxListTile(
                              value: item.isResolved,
                              onChanged: (_) => widget.store
                                  .toggleFollowUpResolved(item.id),
                              title: Text(
                                item.title,
                                style: TextStyle(
                                  decoration: item.isResolved
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              subtitle: Text(
                                '${ws?.title ?? 'Community'} • ${item.assigneeName} • Due ${_formatDate(item.dueDate)}'
                                '${item.note.isNotEmpty ? '\n${item.note}' : ''}',
                              ),
                              isThreeLine: item.note.isNotEmpty,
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
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add_task),
        label: const Text('Add Follow-up'),
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final workshops = widget.store.workshops;
    if (workshops.isEmpty) return;

    final titleCtrl = TextEditingController();
    final assigneeCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    var selectedWorkshopId = workshops.first.id;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('New Community Follow-up'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedWorkshopId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Workshop'),
                  items: workshops
                      .map(
                        (w) => DropdownMenuItem(
                          value: w.id,
                          child: Text(w.title, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedWorkshopId = val);
                    }
                  },
                ),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Follow-up Need'),
                ),
                TextField(
                  controller: assigneeCtrl,
                  decoration: const InputDecoration(labelText: 'Assigned To'),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'Notes'),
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
      ),
    );

    if (saved == true && titleCtrl.text.trim().isNotEmpty) {
      await widget.store.addFollowUp(
        FollowUpItem(
          id: 'fu-${DateTime.now().millisecondsSinceEpoch}',
          workshopId: selectedWorkshopId,
          title: titleCtrl.text.trim(),
          assigneeName: assigneeCtrl.text.trim().isEmpty
              ? 'Community Volunteer'
              : assigneeCtrl.text.trim(),
          dueDate: DateTime.now().add(const Duration(days: 3)),
          isResolved: false,
          note: noteCtrl.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}
