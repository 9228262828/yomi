import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yomi/models/task.dart';
import 'package:yomi/services/task_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TaskStore().clear();
  });

  test('persists and reloads tasks', () async {
    final store = TaskStore();
    final task = YomiTask(
      id: 'one',
      seriesId: 'one',
      title: 'Test persistence',
      createdAt: DateTime(2026, 12, 1),
      dueDate: DateTime(2026, 12, 2),
    );

    await store.add(task);
    await store.load();

    expect(store.tasks, hasLength(1));
    expect(store.tasks.single.title, 'Test persistence');
  });

  test('does not duplicate the next occurrence', () async {
    final store = TaskStore();
    final baseDate = DateTime.now().subtract(const Duration(days: 10));
    final task = YomiTask(
      id: 'repeat-1',
      seriesId: 'repeat-series',
      title: 'Recurring task',
      createdAt: baseDate,
      dueDate: baseDate,
      repeat: RepeatType.daily,
    );
    await store.add(task);

    final first = await store.addNextOccurrence(task);
    final second = await store.addNextOccurrence(task);

    expect(first, isNotNull);
    expect(second, isNull);
    expect(store.tasks.where((item) => item.seriesId == task.seriesId), hasLength(2));
  });
}
