enum WorkshopStatus {
  planned,
  active,
  completed,
  needsFollowUp,
}

class Workshop {
  const Workshop({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.location,
    required this.scheduledAt,
    required this.status,
    required this.organizerId,
    required this.participantCount,
    required this.notes,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String location;
  final DateTime scheduledAt;
  final WorkshopStatus status;
  final String organizerId;
  final int participantCount;
  final String notes;
  final DateTime updatedAt;
}
