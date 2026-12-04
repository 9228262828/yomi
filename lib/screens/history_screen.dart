import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/task_store.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.arabic});
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final tasks = TaskStore.instance.tasks.where((task) => task.isDone).toList()
      ..sort((a, b) => (b.completedAt ?? b.dueDate).compareTo(a.completedAt ?? a.dueDate));
    return Scaffold(
      appBar: AppBar(title: Text(arabic ? 'سجل الإنجاز' : 'Completed history')),
      body: tasks.isEmpty
          ? Center(child: Text(arabic ? 'لسه مفيش مهام مكتملة' : 'No completed tasks yet'))
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                final date = task.completedAt ?? task.dueDate;
                return ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(task.title),
                  subtitle: Text(DateFormat.yMMMd(arabic ? 'ar' : 'en').format(date)),
                );
              },
            ),
    );
  }
}
