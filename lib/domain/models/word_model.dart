class WordModel {
  // 1. Özellikler (Şablonumuzdaki boş kutucuklar)
  final String id;               // Her kelimenin benzersiz kimlik numarası (Metin)
  final String english;          // İngilizce kelime (Metin)
  final String turkish;          // Türkçe anlamı (Metin)
  final String exampleSentence;  // Örnek cümle (Metin)
  final int repetitionCount;     // Kaç kez doğru bilindiği (Tam sayı)
  final DateTime nextReviewDate; // Bir sonraki tekrar tarihi (Tarih)
  final String category;

  // 2. Kurucu Metot (Constructor - Şablonu doldurma kuralı)
  const WordModel({
    required this.id,
    required this.english,
    required this.turkish,
    required this.exampleSentence,
    this.category = 'Genel',
    this.repetitionCount = 0, // Başlangıçta belirtilmezse otomatik 0 olsun
    required this.nextReviewDate,
  });

  // 3. Kopyalayarak Güncelleme (copyWith)
  WordModel copyWith({
    String? id,
    String? english,
    String? turkish,
    String? exampleSentence,
    int? repetitionCount,
    DateTime? nextReviewDate,
  }) {
    return WordModel(
      id: id ?? this.id,
      english: english ?? this.english,
      turkish: turkish ?? this.turkish,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      repetitionCount: repetitionCount ?? this.repetitionCount,
      nextReviewDate: nextReviewDate ?? this.nextReviewDate,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'english': english,
      'turkish': turkish,
      'exampleSentence': exampleSentence,
      'repetitionCount': repetitionCount,
      'nextReviewDate': nextReviewDate.toIso8601String(),
    };
  }

  // YENİ: Veritabanından okunan Map'i tekrar WordModel nesnesine çevirir
  factory WordModel.fromMap(Map<String, dynamic> map) {
    return WordModel(
      id: map['id'] as String,
      english: map['english'] as String,
      turkish: map['turkish'] as String,
      exampleSentence: map['exampleSentence'] as String,
      repetitionCount: map['repetitionCount'] as int,
      nextReviewDate: DateTime.parse(map['nextReviewDate'] as String),
    );
  }
  // YENİ: JSON dosyasından okunan ham veriyi ilk kez WordModel'e çevirir
  factory WordModel.fromJson(Map<String, dynamic> json) {
    return WordModel(
      id: json['id'] as String,
      english: json['english'] as String,
      turkish: json['turkish'] as String,
      exampleSentence: json['exampleSentence'] as String,
      category: json['category'] as String? ?? 'Genel',
      repetitionCount: 0,
      nextReviewDate: DateTime.now(),
    );
  }
}