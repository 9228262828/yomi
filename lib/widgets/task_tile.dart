import 'package:flutter/material.dart';
import '../models/task.dart';
class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.arabic, required this.onChanged, required this.onEdit, required this.onDelete});
  final YomiTask task; final bool arabic; final ValueChanged<bool> onChanged; final VoidCallback onEdit; final VoidCallback onDelete;
  @override Widget build(BuildContext context) => Card(child: ListTile(
    leading: Checkbox(value: task.isDone, onChanged: (v) => onChanged(v ?? false)),
    title: Text(task.title, style: TextStyle(decoration: task.isDone ? TextDecoration.lineThrough : null, color: task.isDone ? Theme.of(context).colorScheme.onSurfaceVariant : null)),
    subtitle: Text([if (task.dueTime != null) task.dueTime!, if (task.repeat != RepeatType.none) (arabic ? (task.repeat == RepeatType.daily ? 'يومي' : 'أسبوعي') : task.repeat.name)].join(' • ')),
    trailing: PopupMenuButton<String>(onSelected: (v) { if (v == 'edit') onEdit(); if (v == 'delete') onDelete(); }, itemBuilder: (_) => [PopupMenuItem(value: 'edit', child: Text(arabic ? 'تعديل' : 'Edit')), PopupMenuItem(value: 'delete', child: Text(arabic ? 'حذف' : 'Delete'))]),
  ));
}
