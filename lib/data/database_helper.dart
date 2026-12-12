import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Lapisan akses SQLite: membuka database dan membuat skema tabel.
class DatabaseHelper {
  DatabaseHelper({this.dbPath});

  /// Kosongkan untuk lokasi default; isi `inMemoryDatabasePath` untuk tes.
  final String? dbPath;
  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = dbPath ?? join(await getDatabasesPath(), 'tugas_kuliah.db');
    return openDatabase(
      path,
      version: 1,
      singleInstance: false,
      onConfigure: (db) async {
        // Wajib agar FOREIGN KEY benar-benar ditegakkan SQLite.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE courses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            lecturer TEXT NOT NULL DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            course_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            due_date TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'todo',
            FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE RESTRICT
          )''');
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}