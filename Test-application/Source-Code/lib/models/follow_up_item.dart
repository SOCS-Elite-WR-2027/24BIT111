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
}
