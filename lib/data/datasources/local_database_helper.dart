import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class LocalDatabaseHelper {
  // Singleton örneği:
  static final LocalDatabaseHelper instance = LocalDatabaseHelper._internal();
  static Database? _database;

  LocalDatabaseHelper._internal();

  // Veritabanı açıksa onu döndür, değilse başlat (Getter syntax: get database):
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Telefonun güvenli veritabanı klasör yolunu bul ve dosya adını ekle:
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'english_practice.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate, // Dosya ilk kez oluşturulurken tabloyu kur
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // SQL tablo oluşturma komutu (Üç tırnak ''' çok satırlı metin yazmayı sağlar):
    await db.execute('''
      CREATE TABLE words (
        id TEXT PRIMARY KEY,
        english TEXT NOT NULL,
        turkish TEXT NOT NULL,
        exampleSentence TEXT NOT NULL,
        repetitionCount INTEGER NOT NULL,
        nextReviewDate TEXT NOT NULL
      )
    ''');
  }
}