import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/focus_model.dart';
import '../models/plant_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // In-memory store used only on web. Persistence across reloads is not
  // supported here — sqflite has no Flutter-web target and wiring the
  // sqlite-wasm build added more breakage than it solved.
  final List<FocusCategory> _webCategories = [
    FocusCategory(id: 1, name: 'Belajar'),
    FocusCategory(id: 2, name: 'Bekerja'),
    FocusCategory(id: 3, name: 'Olahraga'),
    FocusCategory(id: 4, name: 'Santai'),
  ];
  final List<FocusHistory> _webFocusHistory = [];
  final List<DiscoveredPlant> _webPlants = [];
  int _webAutoId = 1;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('touch_some_grass.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE discovered_plants ADD COLUMN image_path TEXT');
          await db.execute('ALTER TABLE discovered_plants ADD COLUMN location TEXT');
        }
        if (oldVersion < 3) {
          // Kolom baru versi 3
          await db.execute('ALTER TABLE discovered_plants ADD COLUMN latin_name TEXT');
          await db.execute('ALTER TABLE discovered_plants ADD COLUMN benefits TEXT');
          await db.execute('ALTER TABLE discovered_plants ADD COLUMN city TEXT');
          await db.execute('ALTER TABLE discovered_plants ADD COLUMN discovered_at TEXT');
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabel Kategori (Modul 7 - Relational)
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // Tabel Riwayat Fokus
    await db.execute('''
      CREATE TABLE focus_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        task_name TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        date TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // Tabel Tanaman (AI Scanner / Grassbook) — versi 3
    await db.execute('''
      CREATE TABLE discovered_plants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        latin_name TEXT,
        benefits TEXT,
        confidence REAL NOT NULL,
        city TEXT,
        discovered_at TEXT NOT NULL,
        image_path TEXT
      )
    ''');

    // Inisialisasi kategori bawaan
    await db.insert('categories', {'name': 'Belajar'});
    await db.insert('categories', {'name': 'Bekerja'});
    await db.insert('categories', {'name': 'Olahraga'});
    await db.insert('categories', {'name': 'Santai'});
  }

  // --- CRUD untuk Kategori ---
  Future<List<FocusCategory>> getCategories() async {
    if (kIsWeb) return List<FocusCategory>.from(_webCategories);
    final db = await instance.database;
    final result = await db.query('categories');
    return result.map((json) => FocusCategory.fromMap(json)).toList();
  }

  // --- CRUD untuk Riwayat Fokus (Modul 6) ---

  // 1. Create (Insert)
  Future<int> insertFocusHistory(FocusHistory history) async {
    if (kIsWeb) {
      final newId = _webAutoId++;
      _webFocusHistory.insert(
        0,
        FocusHistory(
          id: newId,
          taskName: history.taskName,
          durationMinutes: history.durationMinutes,
          date: history.date,
          categoryId: history.categoryId,
          categoryName: _webCategories
              .firstWhere(
                (c) => c.id == history.categoryId,
                orElse: () => FocusCategory(name: ''),
              )
              .name,
        ),
      );
      return newId;
    }
    final db = await instance.database;
    return await db.insert('focus_history', history.toMap());
  }

  // 2. Read (Select dengan JOIN Modul 7)
  Future<List<FocusHistory>> getAllFocusHistory() async {
    if (kIsWeb) return List<FocusHistory>.from(_webFocusHistory);
    final db = await instance.database;
    // Menggunakan JOIN untuk mengambil nama kategori sekaligus
    final result = await db.rawQuery('''
      SELECT focus_history.*, categories.name AS category_name
      FROM focus_history
      INNER JOIN categories ON focus_history.category_id = categories.id
      ORDER BY focus_history.id DESC
    ''');

    return result.map((json) => FocusHistory.fromMap(json)).toList();
  }

  // 3. Update
  Future<int> updateFocusHistory(FocusHistory history) async {
    if (kIsWeb) {
      final idx = _webFocusHistory.indexWhere((h) => h.id == history.id);
      if (idx == -1) return 0;
      _webFocusHistory[idx] = history;
      return 1;
    }
    final db = await instance.database;
    return await db.update(
      'focus_history',
      history.toMap(),
      where: 'id = ?',
      whereArgs: [history.id],
    );
  }

  // 4. Delete
  Future<int> deleteFocusHistory(int id) async {
    if (kIsWeb) {
      final before = _webFocusHistory.length;
      _webFocusHistory.removeWhere((h) => h.id == id);
      return before - _webFocusHistory.length;
    }
    final db = await instance.database;
    return await db.delete(
      'focus_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- CRUD untuk Grassbook (AI Scanner) ---

  // Simpan tanaman yang baru ditemukan
  Future<int> insertDiscoveredPlant(DiscoveredPlant plant) async {
    if (kIsWeb) {
      final newId = _webAutoId++;
      _webPlants.insert(
        0,
        DiscoveredPlant(
          id: newId,
          name: plant.name,
          latinName: plant.latinName,
          benefits: plant.benefits,
          confidence: plant.confidence,
          city: plant.city,
          discoveredAt: plant.discoveredAt,
          imagePath: plant.imagePath,
        ),
      );
      return newId;
    }
    final db = await instance.database;
    return await db.insert('discovered_plants', plant.toMap());
  }

  // Ambil semua tanaman yang sudah di-unlock
  Future<List<DiscoveredPlant>> getDiscoveredPlants() async {
    if (kIsWeb) return List<DiscoveredPlant>.from(_webPlants);
    final db = await instance.database;
    final result = await db.query('discovered_plants', orderBy: 'id DESC');
    return result.map((json) => DiscoveredPlant.fromMapLegacy(json)).toList();
  }

  // Hapus tanaman berdasarkan ID
  Future<int> deleteDiscoveredPlant(int id) async {
    if (kIsWeb) {
      final before = _webPlants.length;
      _webPlants.removeWhere((p) => p.id == id);
      return before - _webPlants.length;
    }
    final db = await instance.database;
    return await db.delete(
      'discovered_plants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
