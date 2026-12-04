enum RepeatType { none, daily, weekly }

class YomiTask {
  const YomiTask({required this.id, required this.title, required this.createdAt, required this.dueDate, this.dueTime, this.repeat = RepeatType.none, this.isDone = false, this.completedAt});
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime dueDate;
  final String? dueTime;
  final RepeatType repeat;
  final bool isDone;
  final DateTime? completedAt;

  YomiTask copyWith({String? title, DateTime? dueDate, String? dueTime, bool clearDueTime = false, RepeatType? repeat, bool? isDone, DateTime? completedAt, bool clearCompletedAt = false}) => YomiTask(
    id: id, title: title ?? this.title, createdAt: createdAt, dueDate: dueDate ?? this.dueDate,
    dueTime: clearDueTime ? null : (dueTime ?? this.dueTime), repeat: repeat ?? this.repeat,
    isDone: isDone ?? this.isDone, completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt));

  Map<String, Object?> toJson() => {'id':id,'title':title,'createdAt':createdAt.toIso8601String(),'dueDate':dueDate.toIso8601String(),'dueTime':dueTime,'repeat':repeat.name,'isDone':isDone,'completedAt':completedAt?.toIso8601String()};
  factory YomiTask.fromJson(Map<String, dynamic> json) => YomiTask(
    id: json['id'] as String, title: json['title'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String), dueDate: DateTime.parse(json['dueDate'] as String),
    dueTime: json['dueTime'] as String?,
    repeat: RepeatType.values.where((e) => e.name == json['repeat']).firstOrNull ?? RepeatType.none,
    isDone: json['isDone'] as bool? ?? false,
    completedAt: json['completedAt'] == null ? null : DateTime.parse(json['completedAt'] as String));
}
