import 'package:flutter_tts/flutter_tts.dart';

// 1. Soyut Sözleşme (Arayüz):
abstract class AudioService {
  Future<void> speak(String text);
  Future<void> stop();
}

// 2. Gerçek Uygulama (implements kelimesi ile sözleşmeyi yerine getiriyoruz):
class FlutterTtsService implements AudioService {
  final FlutterTts _flutterTts = FlutterTts();

  // Kurucu metot çalıştığında dil ve hız ayarlarını yap:
  FlutterTtsService() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage('en-US'); // Amerikan İngilizcesi aksanı
    await _flutterTts.setSpeechRate(0.45);  // Anlaşılır, hafif yavaş okuma hızı (0.0 - 1.0 arası)
    await _flutterTts.setPitch(1.0);        // Normal ses tonu
  }

  @override
  Future<void> speak(String text) async {
    await _flutterTts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _flutterTts.stop();
  }
}