import 'package:flutter/material.dart';
import 'data/datasources/seed_vocabulary.dart';
import 'data/repositories/sqflite_word_repository.dart';
import 'domain/repositories/word_repository.dart';
import 'presentation/screens/main_navigation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final WordRepository repository = SqfliteWordRepository();

  // Veritabanı boşsa JSON dosyasındaki kelimeleri yükle:
  final existingWords = await repository.getAllWords();
  if (existingWords.isEmpty) {
    final initialWords = await SeedVocabulary.loadInitialWords();
    for (final word in initialWords) {
      await repository.insertWord(word);
    }
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MainNavigationScreen(repository: repository),
    ),
  );
}