
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:project_uas/data/database_helper.dart';
import 'package:project_uas/data/models/course.dart';
import 'package:project_uas/data/repositories/course_repository.dart';

void main() {
  late DatabaseHelper helper;
  late CourseRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    helper = DatabaseHelper(dbPath: inMemoryDatabasePath);
    repository = CourseRepository(helper);
  });

  tearDown(() async {
    await helper.close();
  });

  group('Course Repository Test', () {
    test('Mata kuliah berhasil ditambahkan dan dibaca', () async {
      const course = Course(
        name: 'Pemrograman Perangkat Bergerak',
        lecturer: 'Pak Budi',
      );

      await repository.addCourse(course);

      final courses = await repository.getCourses();

      expect(courses.length, 1);
      expect(courses.first.name, 'Pemrograman Perangkat Bergerak');
      expect(courses.first.lecturer, 'Pak Budi');
    });

    test('Mata kuliah berhasil diubah', () async {
      final id = await repository.addCourse(
        const Course(name: 'Basis Data'),
      );

      await repository.updateCourse(
        Course(id: id, name: 'Basis Data Lanjut'),
      );

      final courses = await repository.getCourses();

      expect(courses.first.name, 'Basis Data Lanjut');
    });

    test('Mata kuliah berhasil dihapus', () async {
      final id = await repository.addCourse(
        const Course(name: 'Matematika'),
      );

      await repository.deleteCourse(id);

      final courses = await repository.getCourses();

      expect(courses, isEmpty);
    });
  });
}
