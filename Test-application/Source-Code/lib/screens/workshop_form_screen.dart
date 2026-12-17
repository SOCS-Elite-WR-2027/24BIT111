import 'package:flutter/material.dart';

import '../models/workshop.dart';
import '../state/workiva_store.dart';

class WorkshopFormScreen extends StatefulWidget {
  const WorkshopFormScreen({
    super.key,
    required this.store,
    this.existing,
  });

  final WorkivaStore store;
  final Workshop? existing;

  @override
  State<WorkshopFormScreen> createState() => _WorkshopFormScreenState();
}

class _WorkshopFormScreenState extends State<WorkshopFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _participantsCtrl;
  late final TextEditingController _notesCtrl;

  late WorkshopStatus _status;
  late String _organizerId;
  late DateTime _scheduledAt;

  @override
  void initState() {
    super.initState();
    final ws = widget.existing;
    _titleCtrl = TextEditingController(text: ws?.title ?? '');
    _categoryCtrl = TextEditingController(text: ws?.category ?? '');
    _locationCtrl = TextEditingController(text: ws?.location ?? '');
    _descCtrl = TextEditingController(text: ws?.description ?? '');
    _participantsCtrl = TextEditingController(
      text: (ws?.participantCount ?? 15).toString(),
    );
    _notesCtrl = TextEditingController(text: ws?.notes ?? '');
    _status = ws?.status ?? WorkshopStatus.planned;
    _organizerId = ws?.organizerId ??
        (widget.store.organizers.isNotEmpty
            ? widget.store.organizers.first.id
            : '');
    _scheduledAt =
        ws?.scheduledAt ?? DateTime.now().add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _locationCtrl.dispose();
    _descCtrl.dispose();
    _participantsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final workshop = Workshop(
      id: widget.existing?.id ?? 'ws-${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      scheduledAt: _scheduledAt,
      status: _status,
      organizerId: _organizerId,
      participantCount: int.tryParse(_participantsCtrl.text.trim()) ?? 0,
      notes: _notesCtrl.text.trim(),
      updatedAt: DateTime.now(),
    );

    await widget.store.upsertWorkshop(workshop);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final organizers = widget.store.organizers;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'New Workshop' : 'Edit Workshop',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Workshop Title',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                labelText: 'Category (e.g., Gardening, Repair, Safety)',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Category is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _locationCtrl,
              decoration: const InputDecoration(
                labelText: 'Neighbourhood Location',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Location is required' : null,
            ),
            const SizedBox(height: 12),
            if (organizers.isNotEmpty)
              DropdownButtonFormField<String>(
                initialValue: organizers.any((o) => o.id == _organizerId)
                    ? _organizerId
                    : organizers.first.id,
                decoration: const InputDecoration(
                  labelText: 'Organizer',
                  border: OutlineInputBorder(),
                ),
                items: organizers
                    .map(
                      (o) => DropdownMenuItem(
                        value: o.id,
                        child: Text('${o.name} (${o.neighbourhoodArea})'),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _organizerId = val);
                },
              ),
            const SizedBox(height: 12),
            DropdownButtonFormField<WorkshopStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
              items: WorkshopStatus.values
                  .map(
                    (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _status = val);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _participantsCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Expected Participants',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Description is required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Follow-up / Coordinator Notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: Text(
                widget.existing == null ? 'Create Workshop' : 'Save Changes',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
