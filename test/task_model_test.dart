import 'package:flutter_test/flutter_test.dart';
import 'package:yomi/models/task.dart';

void main() {
  group('YomiTask serialization', () {
    test('round trips all task fields', () {
      final task = YomiTask(
        id: 'task-1',
        seriesId: 'series-1',
        title: 'Read a chapter',
        createdAt: DateTime(2026, 12, 1, 9),
        dueDate: DateTime(2026, 12, 2),
        dueTime: '18:30',
        repeat: RepeatType.weekly,
        isDone: true,
        completedAt: DateTime(2026, 12, 2, 18, 20),
      );

      final restored = YomiTask.fromJson(task.toJson());
      expect(restored.id, task.id);
      expect(restored.seriesId, task.seriesId);
      expect(restored.title, task.title);
      expect(restored.dueDate, task.dueDate);
      expect(restored.dueTime, task.dueTime);
      expect(restored.repeat, task.repeat);
      expect(restored.isDone, isTrue);
      expect(restored.completedAt, task.completedAt);
    });

    test('supports older records without series or completion fields', () {
      final restored = YomiTask.fromJson({
        'id': 'legacy',
        'title': 'Legacy task',
        'createdAt': '2026-12-01T09:00:00.000',
        'dueDate': '2026-12-02T00:00:00.000',
      });
      expect(restored.seriesId, 'legacy');
      expect(restored.repeat, RepeatType.none);
      expect(restored.isDone, isFalse);
      expect(restored.completedAt, isNull);
    });
  });
}
