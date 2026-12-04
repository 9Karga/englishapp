import '../models/word_model.dart';

abstract class WordRepository {
  Future<List<WordModel>> getAllWords();
  Future<void> insertWord(WordModel word);
  Future<void> updateWord(WordModel word);
}