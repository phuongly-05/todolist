class Task {
  String id;
  String title;
  String description;
  DateTime? deadline;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.deadline,
    this.isCompleted = false,
  });

  bool get isOverdue {
    if (deadline == null || isCompleted) return false;
    return DateTime.now().isAfter(deadline!);
  }

  int get notifId => id.hashCode;
}
