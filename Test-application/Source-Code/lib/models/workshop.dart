enum WorkshopStatus {
  planned('Planned'),
  active('Active'),
  completed('Completed'),
  needsFollowUp('Needs Follow-up');

  const WorkshopStatus(this.label);
  final String label;

  static WorkshopStatus fromName(String value) {
    return WorkshopStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => WorkshopStatus.planned,
    );
  }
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

  Workshop copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? location,
    DateTime? scheduledAt,
    WorkshopStatus? status,
    String? organizerId,
    int? participantCount,
    String? notes,
    DateTime? updatedAt,
  }) {
    return Workshop(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
      organizerId: organizerId ?? this.organizerId,
      participantCount: participantCount ?? this.participantCount,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'location': location,
        'scheduledAt': scheduledAt.toIso8601String(),
        'status': status.name,
        'organizerId': organizerId,
        'participantCount': participantCount,
        'notes': notes,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Workshop.fromJson(Map<String, dynamic> json) => Workshop(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        description: json['description'] as String,
        location: json['location'] as String,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        status: WorkshopStatus.fromName(json['status'] as String),
        organizerId: json['organizerId'] as String,
        participantCount: (json['participantCount'] as num?)?.toInt() ?? 0,
        notes: (json['notes'] as String?) ?? '',
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
