enum Priority {
  low('Low'),
  medium('Medium'),
  high('High');

  const Priority(this.label);
  final String label;
  static Priority parse(String value) =>
      values.byName(value.trim().toLowerCase());
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.note = '',
    this.done = false,
    this.priority = Priority.medium,
    required this.deadline,
    required this.createdAt,
    required this.updatedAt,
  });
  final int id;
  final String title, note;
  final bool done;
  final Priority priority;
  final DateTime deadline, createdAt, updatedAt;

  TaskItem copyWith({
    int? id,
    String? title,
    String? note,
    bool? done,
    Priority? priority,
    DateTime? deadline,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TaskItem(
    id: id ?? this.id,
    title: title ?? this.title,
    note: note ?? this.note,
    done: done ?? this.done,
    priority: priority ?? this.priority,
    deadline: deadline ?? this.deadline,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  String get dateLabel => deadline.toIso8601String().split('T').first;
  bool overdueOn(DateTime today) =>
      !done &&
      DateTime(
        deadline.year,
        deadline.month,
        deadline.day,
      ).isBefore(DateTime(today.year, today.month, today.day));

  factory TaskItem.fromJson(Map<String, dynamic> json) => TaskItem(
    id: int.parse(json['id'].toString()),
    title: json['title'] as String,
    note: json['note'] as String? ?? '',
    done: switch (json['done']) {
      true || 1 || '1' => true,
      false || 0 || '0' => false,
      _ => throw const FormatException('Status tugas tidak valid'),
    },
    priority: Priority.parse(json['priority'] as String),
    deadline: DateTime.parse(json['deadline'] as String),
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse(json['updated_at'] as String),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'done': done ? 1 : 0,
    'priority': priority.label,
    'deadline': dateLabel,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };
}
