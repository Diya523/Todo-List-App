
class Task {
  String id;
  String title;
  String description;
  DateTime? deadline;
  bool completed;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.deadline,
    this.completed = false,
  });
}

class TaskResult {
  Task? task;
  bool wasDeleted;

  TaskResult({
    this.task,
    this.wasDeleted = false,
  });
}
