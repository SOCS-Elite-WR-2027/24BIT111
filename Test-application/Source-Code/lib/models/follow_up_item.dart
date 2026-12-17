class FollowUpItem {
  const FollowUpItem({
    required this.id,
    required this.workshopId,
    required this.title,
    required this.assigneeName,
    required this.dueDate,
    required this.isResolved,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String workshopId;
  final String title;
  final String assigneeName;
  final DateTime dueDate;
  final bool isResolved;
  final String note;
  final DateTime createdAt;

  FollowUpItem copyWith({
    String? id,
    String? workshopId,
    String? title,
    String? assigneeName,
    DateTime? dueDate,
    bool? isResolved,
    String? note,
    DateTime? createdAt,
  }) {
    return FollowUpItem(
      id: id ?? this.id,
      workshopId: workshopId ?? this.workshopId,
      title: title ?? this.title,
      assigneeName: assigneeName ?? this.assigneeName,
      dueDate: dueDate ?? this.dueDate,
      isResolved: isResolved ?? this.isResolved,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'workshopId': workshopId,
        'title': title,
        'assigneeName': assigneeName,
        'dueDate': dueDate.toIso8601String(),
        'isResolved': isResolved,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory FollowUpItem.fromJson(Map<String, dynamic> json) => FollowUpItem(
        id: json['id'] as String,
        workshopId: json['workshopId'] as String,
        title: json['title'] as String,
        assigneeName: json['assigneeName'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        isResolved: json['isResolved'] as bool? ?? false,
        note: (json['note'] as String?) ?? '',
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
