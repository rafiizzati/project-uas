
import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas/data/models/course.dart';

void main() {
  group('Course Model Test', () {
    test('Course dapat diubah menjadi Map', () {
      const course = Course(
        id: 1,
        name: 'Pemrograman Perangkat Bergerak',
        lecturer: 'Pak Budi',
      );

      final map = course.toMap();

      expect(map['id'], 1);
      expect(map['name'], 'Pemrograman Perangkat Bergerak');
      expect(map['lecturer'], 'Pak Budi');
    });

    test('Course dapat dibuat kembali dari Map', () {
      final map = {
        'id': 1,
        'name': 'Basis Data',
        'lecturer': 'Bu Ani',
      };

      final course = Course.fromMap(map);

      expect(course.id, 1);
      expect(course.name, 'Basis Data');
      expect(course.lecturer, 'Bu Ani');
    });
  });
}
