import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskStore {
  TaskStore._();
  static final TaskStore instance = TaskStore._();
  static const _storageKey = 'yomi.tasks.v2';
  final List<YomiTask> _tasks = [];
  List<YomiTask> get tasks => List.unmodifiable(_tasks);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    _tasks.clear();
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        _tasks.add(YomiTask.fromJson(Map<String, dynamic>.from(item as Map)));
      }
    } catch (_) {
      await prefs.setString('yomi.tasks.recovery', raw);
      _tasks.clear();
    }
  }
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_tasks.map((e) => e.toJson()).toList()));
  }
  Future<void> add(YomiTask task) async { _tasks.add(task); await _save(); }
  Future<void> update(YomiTask task) async { final i = _tasks.indexWhere((e) => e.id == task.id); if (i < 0) return; _tasks[i] = task; await _save(); }
  Future<void> delete(String id) async { _tasks.removeWhere((e) => e.id == id); await _save(); }
  Future<void> clear() async { _tasks.clear(); await _save(); }
  Future<YomiTask?> createNext(YomiTask task) async {
    if (task.repeat == RepeatType.none) return null;
    final step = task.repeat == RepeatType.daily ? 1 : 7;
    final nextDate = dateOnly(task.dueDate).add(Duration(days: step));
    final exists = _tasks.any((e) => e.title == task.title && e.repeat == task.repeat && sameDate(e.dueDate, nextDate));
    if (exists) return null;
    final next = YomiTask(id: DateTime.now().microsecondsSinceEpoch.toString(), title: task.title, createdAt: DateTime.now(), dueDate: nextDate, dueTime: task.dueTime, repeat: task.repeat);
    await add(next); return next;
  }
}
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool sameDate(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
