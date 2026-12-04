import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/task_store.dart';
import '../services/notification_service.dart';
import '../widgets/task_tile.dart';
import 'task_editor_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.arabic, required this.themeMode, required this.onLanguageChanged, required this.onThemeChanged});
  final bool arabic; final ThemeMode themeMode; final ValueChanged<bool> onLanguageChanged; final ValueChanged<ThemeMode> onThemeChanged;
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final _store = TaskStore.instance; late DateTime _selected = dateOnly(DateTime.now());
  bool get ar => widget.arabic;
  List<YomiTask> get _visible { final list = _store.tasks.where((t) => sameDate(t.dueDate, _selected)).toList(); list.sort((a,b) { if (a.isDone != b.isDone) return a.isDone ? 1 : -1; return (a.dueTime ?? '99:99').compareTo(b.dueTime ?? '99:99'); }); return list; }
  Future<void> _open({YomiTask? task}) async {
    final result = await Navigator.push<YomiTask>(context, MaterialPageRoute(builder: (_) => TaskEditorScreen(arabic: ar, initialDate: _selected, task: task)));
    if (result == null) return;
    if (task == null) { await _store.add(result); } else { await NotificationService.cancel(task); await _store.update(result); }
    await NotificationService.schedule(result, arabic: ar); if (mounted) setState(() {});
  }
  Future<void> _toggle(YomiTask task, bool done) async {
    final updated = task.copyWith(isDone: done, completedAt: done ? DateTime.now() : null, clearCompletedAt: !done);
    await _store.update(updated); await NotificationService.cancel(task);
    if (done) { final next = await _store.createNext(task); if (next != null) await NotificationService.schedule(next, arabic: ar); }
    else { await NotificationService.schedule(updated, arabic: ar); }
    if (mounted) setState(() {});
  }
  Future<void> _delete(YomiTask task) async { await NotificationService.cancel(task); await _store.delete(task.id); if (mounted) setState(() {}); }
  @override Widget build(BuildContext context) {
    final tasks = _visible; final done = tasks.where((t) => t.isDone).length; final progress = tasks.isEmpty ? 0.0 : done / tasks.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('YOMI', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.3)),
        actions: [
          IconButton(
            tooltip: ar ? 'السجل' : 'History',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(arabic: ar))),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: ar ? 'الإعدادات' : 'Settings',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SettingsScreen(
              arabic: ar,
              themeMode: widget.themeMode,
              onLanguageChanged: widget.onLanguageChanged,
              onThemeChanged: widget.onThemeChanged,
              onCleared: () => setState(() {}),
            ))),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _open(), icon: const Icon(Icons.add), label: Text(ar ? 'مهمة جديدة' : 'New task')),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
        Text(DateFormat('EEEE، d MMMM', ar ? 'ar' : 'en').format(_selected), style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 6),
        Text(ar ? 'مهام اليوم' : "Today's tasks", style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 14),
        _DateStrip(selected: _selected, arabic: ar, onSelected: (d) => setState(() => _selected = d)), const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Expanded(child: Text(ar ? 'إنجازك النهارده' : 'Your progress', style: const TextStyle(fontWeight: FontWeight.bold))), Text('$done / ${tasks.length}', style: const TextStyle(fontWeight: FontWeight.bold))]), const SizedBox(height: 12), LinearProgressIndicator(value: progress, minHeight: 8), const SizedBox(height: 8), Text(tasks.isEmpty ? (ar ? 'ابدأ بإضافة أول مهمة ليومك' : 'Add your first task') : (ar ? 'كمّل خطوة كمان وخلي يومك أحسن' : 'Keep going, one step at a time'))]))),
        const SizedBox(height: 18), Text(ar ? 'قائمة المهام' : 'Task list', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8),
        if (tasks.isEmpty) Card(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [const Icon(Icons.wb_sunny_outlined, size: 40), const SizedBox(height: 8), Text(ar ? 'يومك لسه فاضي' : 'Your day is clear'), Text(ar ? 'ضيف أول مهمة وابدأ تنظم يومك.' : 'Add your first task and get organized.'), const SizedBox(height: 8), FilledButton.tonal(onPressed: () => _open(), child: Text(ar ? 'إضافة مهمة' : 'Add task'))]))) else ...tasks.map((t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: TaskTile(task: t, arabic: ar, onChanged: (v) => _toggle(t,v), onEdit: () => _open(task: t), onDelete: () => _delete(t)))),
        const SizedBox(height: 16), _WeekSummary(tasks: _store.tasks, arabic: ar),
      ]),
    );
  }
}
class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.selected, required this.arabic, required this.onSelected});
  final DateTime selected;
  final bool arabic;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final start = dateOnly(selected).subtract(Duration(days: selected.weekday - 1));
    final labels = arabic ? ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'] : ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: List.generate(7, (index) {
        final day = start.add(Duration(days: index));
        final active = sameDate(day, selected);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onSelected(day),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(labels[index], style: TextStyle(color: active ? Colors.white : null)),
                    const SizedBox(height: 5),
                    Text('${day.day}', style: TextStyle(color: active ? Colors.white : null, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.tasks, required this.arabic}); final List<YomiTask> tasks; final bool arabic;
  @override Widget build(BuildContext context) { final today = dateOnly(DateTime.now()); final start = today.subtract(Duration(days: today.weekday - 1)); final end = start.add(const Duration(days:7)); final week = tasks.where((t) => !dateOnly(t.dueDate).isBefore(start) && dateOnly(t.dueDate).isBefore(end)).toList(); final done = week.where((t) => t.isDone).length; final percent = week.isEmpty ? 0 : (done / week.length * 100).round(); return Card(child: ListTile(leading: const Icon(Icons.insights), title: Text(arabic ? 'ملخص الأسبوع' : 'This week'), subtitle: Text(arabic ? 'أنجزت $done من ${week.length} مهمة' : 'Completed $done of ${week.length} tasks'), trailing: Text('$percent%', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)))); }
}
