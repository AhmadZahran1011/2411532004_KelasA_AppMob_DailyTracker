import 'package:dailytracker_2004/models/task_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Task Model', () {
    test('Task yang belum selesai memiliki status pending', () {
      final task = Task(
        id: 1,
        title: 'Belajar Flutter',
        description: 'Menyelesaikan unit test dan widget test',
        date: DateTime(2026, 12, 15),
        time: '09:30',
        isCompleted: false,
      );

      expect(task.isCompleted, isFalse);
      expect(task.isPending, isTrue);
      expect(task.isValid, isTrue);
      expect(task.scheduledDateTime, DateTime(2026, 12, 15, 9, 30));
    });

    test('Task memvalidasi judul kosong dan format waktu tidak valid', () {
      final emptyTitle = Task(
        title: '   ',
        description: '',
        date: DateTime(2026, 12, 15),
        time: '10:00',
      );
      final invalidTime = Task(
        title: 'Rapat',
        description: '',
        date: DateTime(2026, 12, 15),
        time: '25:99',
      );

      expect(emptyTitle.isValid, isFalse);
      expect(invalidTime.isValid, isFalse);
    });

    test('toMap dan fromMap mempertahankan data Task dengan benar', () {
      final original = Task(
        id: 7,
        title: 'Olahraga Pagi',
        description: 'Jogging 30 menit',
        date: DateTime(2026, 12, 15),
        time: '06:15',
        isCompleted: true,
      );

      final map = original.toMap();
      final restored = Task.fromMap(map);

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.dateOnly, original.dateOnly);
      expect(restored.time, original.time);
      expect(restored.isCompleted, isTrue);
      expect(restored.isPending, isFalse);
    });
  });
}
