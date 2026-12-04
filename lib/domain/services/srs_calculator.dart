import '../models/word_model.dart';

// Kullanıcının verebileceği 3 sabit yanıt türü:
enum ReviewQuality { hard, medium, easy }

class SrsCalculator {
  // Kelimeyi ve kullanıcının cevabını alıp, güncellenmiş yeni kelime nesnesini döndürür:
  WordModel calculateNextReview(WordModel word, ReviewQuality quality) {
    final now = DateTime.now();

    switch (quality) {
      case ReviewQuality.hard:
      // Zorlandıysa tekrar sayısını sıfırla, 1 gün sonraya planla:
        return word.copyWith(
          repetitionCount: 0,
          nextReviewDate: now.add(const Duration(days: 1)),
        );

      case ReviewQuality.medium:
      // Orta dediyse tekrar sayısını 1 artır, 3 gün sonraya planla:
        return word.copyWith(
          repetitionCount: word.repetitionCount + 1,
          nextReviewDate: now.add(const Duration(days: 3)),
        );

      case ReviewQuality.easy:
      // Kolay dediyse tekrar sayısını 1 artır, her tekrarda 7 günün katları kadar ileri at:
        final newRepetition = word.repetitionCount + 1;
        return word.copyWith(
          repetitionCount: newRepetition,
          nextReviewDate: now.add(Duration(days: newRepetition * 7)),
        );
    }
  }
}