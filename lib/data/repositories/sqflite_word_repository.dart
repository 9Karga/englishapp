import 'package:sqflite/sqflite.dart';
import '../../domain/models/word_model.dart';
import '../../domain/repositories/word_repository.dart';
import '../datasources/local_database_helper.dart';

class SqfliteWordRepository implements WordRepository {
  final LocalDatabaseHelper _dbHelper = LocalDatabaseHelper.instance;

  @override
  Future<List<WordModel>> getAllWords() async {
    final db = await _dbHelper.database;
    final maps = await db.query('words');
    return maps.map((map) => WordModel.fromMap(map)).toList();
  }

  @override
  Future<List<WordModel>> getDueWords({String? category}) async {
    final allWords = await getAllWords();
    final now = DateTime.now();

    return allWords.where((word) {
      final isDue = !word.nextReviewDate.isAfter(now);
      // Kategori seçilmemişse veya 'Tümü' ise hepsini al, seçildiyse sadece o kategoriyi al:
      final matchesCategory = (category == null || category == 'Tümü')
          ? true
          : word.category == category;
      return isDue && matchesCategory;
    }).toList();
  }

  @override
  Future<void> insertWord(WordModel word) async {
    final db = await _dbHelper.database;
    await db.insert(
      'words',
      word.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateWord(WordModel word) async {
    final db = await _dbHelper.database;
    await db.update(
      'words',
      word.toMap(),
      where: 'id = ?',
      whereArgs: [word.id],
    );
  }

  @override
  Future<void> deleteWord(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'words',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}