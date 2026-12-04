import 'package:flutter/material.dart';
import '../../domain/models/word_model.dart';
import '../../domain/services/srs_calculator.dart';

class FillBlankWidget extends StatefulWidget {
  final WordModel word;
  // Cevap değerlendirildiğinde sonucu üst ekrana bildiren fonksiyon:
  final Function(ReviewQuality quality) onCompleted;

  const FillBlankWidget({
    super.key,
    required this.word,
    required this.onCompleted,
  });

  @override
  State<FillBlankWidget> createState() => _FillBlankWidgetState();
}

class _FillBlankWidgetState extends State<FillBlankWidget> {
  final _answerController = TextEditingController();
  bool _isChecked = false; // Kullanıcı "Kontrol Et" butonuna bastı mı?
  bool _isCorrect = false; // Yazdığı cevap doğru mu?

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  // Cümle içindeki hedef kelimeyi boşlukla (_______) değiştiren yardımcı metot:
  String _getMaskedSentence() {
    return widget.word.exampleSentence.replaceAll(
      RegExp(RegExp.escape(widget.word.english), caseSensitive: false),
      '_______',
    );
  }

  void _checkAnswer() {
    final userAnswer = _answerController.text.trim().toLowerCase();
    final correctAnswer = widget.word.english.trim().toLowerCase();

    if (userAnswer.isEmpty) return; // Boşsa işlem yapma

    setState(() {
      _isChecked = true;
      _isCorrect = (userAnswer == correctAnswer);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1E1E1E),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: !_isChecked
              ? Colors.transparent
              : (_isCorrect ? Colors.greenAccent : Colors.redAccent),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'BOŞLUK DOLDURMA',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.amberAccent,
                fontSize: 12,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // İpucu olarak Türkçe anlamı göster:
            Text(
              'Anlamı: ${widget.word.turkish}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 20),

            // Kelimesi gizlenmiş örnek cümle:
            Text(
              '"${_getMaskedSentence()}"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // Cevap giriş kutusu:
            TextField(
              controller: _answerController,
              enabled: !_isChecked, // Kontrol edildikten sonra kutuyu kilitle
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: 'Eksik kelimeyi yazın...',
                hintStyle: const TextStyle(color: Colors.white30),
                filled: true,
                fillColor: const Color(0xFF121212),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Henüz kontrol edilmediyse "Kontrol Et", edildiyse Sonuç + "Devam Et" göster:
            if (!_isChecked)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _checkAnswer,
                child: const Text(
                  'Kontrol Et',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              )
            else ...[
              // Spread operatörü (...[]): Birden fazla widget'ı tek bir else bloğuna ekler
              Text(
                _isCorrect
                    ? 'Harika! Doğru cevap.'
                    : 'Yanlış. Doğrusu: ${widget.word.english}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _isCorrect ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isCorrect ? Colors.greenAccent : Colors.redAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                // Doğruysa 'easy', yanlışsa 'hard' olarak üst ekrana bildir:
                onPressed: () => widget.onCompleted(
                  _isCorrect ? ReviewQuality.easy : ReviewQuality.hard,
                ),
                child: const Text(
                  'Devam Et',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}