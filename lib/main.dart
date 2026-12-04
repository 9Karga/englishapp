import 'package:flutter/material.dart';
import 'data/repositories/sqflite_word_repository.dart';
import 'domain/models/word_model.dart';
import 'domain/repositories/word_repository.dart';
import 'presentation/screens/practice_screen.dart';

Future<void> main() async {
  // Flutter motorunun veritabanı gibi yerel eklentilerle konuşabilmesi için şarttır:
  WidgetsFlutterBinding.ensureInitialized();

  // SOLID: Repository örneğini en üst katmanda oluşturup içeri enjekte ediyoruz (Dependency Injection)
  final WordRepository repository = SqfliteWordRepository();

  // Veritabanı henüz boşsa başlangıç için 3 örnek kelime ekle:
  final existingWords = await repository.getAllWords();
  if (existingWords.isEmpty) {
    await repository.insertWord(
      WordModel(
        id: '1',
        english: 'Resilient',
        turkish: 'Dayanıklı, çabuk toparlanan',
        exampleSentence: 'She is very resilient and never gives up.',
        nextReviewDate: DateTime.now(),
      ),
    );
    await repository.insertWord(
      WordModel(
        id: '2',
        english: 'Inevitable',
        turkish: 'Kaçınılmaz',
        exampleSentence: 'Change is an inevitable part of life.',
        nextReviewDate: DateTime.now(),
      ),
    );
    await repository.insertWord(
      WordModel(
        id: '3',
        english: 'Ephemeral',
        turkish: 'Kısa ömürlü, geçici',
        exampleSentence: 'Fame in the digital age is often ephemeral.',
        nextReviewDate: DateTime.now(),
      ),
    );
  }

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PracticeScreen(repository: repository),
    ),
  );
}