import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/word_model.dart';

class SeedVocabulary {
  static const List<String> categories = [
    'En Sık Fiiller',
    'Bağlaçlar',
    'Sıfatlar',
    'Meyveler',
    'Zaman & Saat',
    'Sayılar',
    'Genel',
  ];

  // JSON dosyasını asenkron okuyup WordModel listesine dönüştürür:
  static Future<List<WordModel>> loadInitialWords() async {
    final String jsonString = await rootBundle.loadString('assets/initial_words.json');
    final List<dynamic> decodedList = jsonDecode(jsonString) as List<dynamic>;

    return decodedList
        .map((item) => WordModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}