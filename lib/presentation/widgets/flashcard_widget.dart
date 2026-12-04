import 'package:flutter/material.dart';
import '../../domain/models/word_model.dart';

class FlashcardWidget extends StatelessWidget {
  final WordModel word;
  final bool isFlipped;
  final VoidCallback onTap;
  final VoidCallback onSpeak; // Yeni: Ses butonuna basıldığında çalışacak callback

  const FlashcardWidget({
    super.key,
    required this.word,
    required this.isFlipped,
    required this.onTap,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: isFlipped ? const Color(0xFF252836) : const Color(0xFF1E1E1E),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isFlipped ? Colors.tealAccent.withValues(alpha: 0.5) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 24.0),
          child: isFlipped ? _buildBackContent() : _buildFrontContent(),
        ),
      ),
    );
  }

  Widget _buildFrontContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Üst satırda etiket ve sağda sesli okuma butonu:
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 48), // Başlığı tam ortalamak için dengeleyici boşluk
            const Text(
              'İNGİLİZCE KELİME',
              style: TextStyle(
                color: Colors.tealAccent,
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.volume_up_rounded, color: Colors.tealAccent, size: 28),
              onPressed: onSpeak, // Dışarıdan gelen seslendirme fonksiyonunu tetikler
              tooltip: 'Dinle',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          word.english,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 36,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'Anlamını görmek için karta dokun',
          style: TextStyle(color: Colors.white38, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildBackContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'TÜRKÇE ANLAMI',
          style: TextStyle(
            color: Colors.amberAccent,
            fontSize: 12,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          word.turkish,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        const Divider(color: Colors.white24),
        const SizedBox(height: 16),
        Text(
          '"${word.exampleSentence}"',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 16,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}