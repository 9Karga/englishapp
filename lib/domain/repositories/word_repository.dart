import '../models/word_model.dart';

abstract class WordRepository {
  Future<List<WordModel>> getAllWords();
  Future<List<WordModel>> getDueWords({String? category});
  Future<void> insertWord(WordModel word);
  Future<void> updateWord(WordModel word);
  Future<void> deleteWord(String id);
}