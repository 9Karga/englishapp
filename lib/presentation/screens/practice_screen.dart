import 'package:flutter/material.dart';
import '../../domain/models/word_model.dart';
import '../../domain/repositories/word_repository.dart';
import '../../domain/services/srs_calculator.dart';
import '../../services/tts_service.dart';
import '../widgets/flashcard_widget.dart';
import 'add_word_screen.dart';

class PracticeScreen extends StatefulWidget {
  // Ekran artık sabit liste değil, veritabanı sözleşmesi (WordRepository) alıyor:
  final WordRepository repository;

  const PracticeScreen({super.key, required this.repository});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final AudioService _audioService = FlutterTtsService();
  final SrsCalculator _srsCalculator = SrsCalculator();

  List<WordModel> _wordList = [];
  bool _isLoading = true; // Veritabanından veriler okunurken bekleme göstergesi için
  int _currentIndex = 0;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _loadWords(); // Ekran açılır açılmaz veritabanından kelimeleri çek
  }

  Future<void> _loadWords() async {
    final words = await widget.repository.getAllWords();
    setState(() {
      _wordList = words;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _audioService.stop();
    super.dispose();
  }

  void _flipCard() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  Future<void> _handleReview(ReviewQuality quality) async {
    final currentWord = _wordList[_currentIndex];
    final updatedWord = _srsCalculator.calculateNextReview(currentWord, quality);

    // YENİ: Güncellenen tekrar tarihini ve sayısını kalıcı veritabanına kaydet!
    await widget.repository.updateWord(updatedWord);

    _wordList[_currentIndex] = updatedWord;

    setState(() {
      if (quality == ReviewQuality.hard) {
        _wordList.add(updatedWord);
      }
      _isFlipped = false;
      _currentIndex++;
    });
  }

  Future<void> _navigateToAddWord() async {
    final WordModel? newWord = await Navigator.push<WordModel>(
      context,
      MaterialPageRoute(builder: (context) => const AddWordScreen()),
    );

    if (newWord != null) {
      // YENİ: Eklenen kelimeyi kalıcı veritabanına yaz!
      await widget.repository.insertWord(newWord);

      setState(() {
        _wordList.add(newWord);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${newWord.english}" kalıcı olarak kaydedildi!'),
            backgroundColor: Colors.teal,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = _currentIndex >= _wordList.length;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Kelime Pratiği'),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.tealAccent,
        foregroundColor: Colors.black,
        onPressed: _navigateToAddWord,
        child: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        // Veriler henüz diskten okunuyorsa dönen yükleme halkası göster:
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
            : (isCompleted ? _buildCompletedView() : _buildPracticeView()),
      ),
    );
  }

  Widget _buildPracticeView() {
    final currentWord = _wordList[_currentIndex];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${_currentIndex + 1} / ${_wordList.length}',
          style: const TextStyle(color: Colors.white54, fontSize: 16),
        ),
        const SizedBox(height: 16),
        FlashcardWidget(
          word: currentWord,
          isFlipped: _isFlipped,
          onTap: _flipCard,
          onSpeak: () => _audioService.speak(currentWord.english),
        ),
        const SizedBox(height: 32),
        if (_isFlipped)
          Row(
            children: [
              _buildDifficultyButton('Zor', Colors.redAccent, ReviewQuality.hard),
              const SizedBox(width: 12),
              _buildDifficultyButton('Orta', Colors.orangeAccent, ReviewQuality.medium),
              const SizedBox(width: 12),
              _buildDifficultyButton('Kolay', Colors.greenAccent, ReviewQuality.easy),
            ],
          )
        else
          const SizedBox(height: 48),
      ],
    );
  }

  Widget _buildDifficultyButton(String label, Color color, ReviewQuality quality) {
    return Expanded(
      child: SizedBox(
        height: 48,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.15),
            foregroundColor: color,
            side: BorderSide(color: color),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => _handleReview(quality),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletedView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.tealAccent, size: 80),
          const SizedBox(height: 16),
          const Text(
            'Oturum Tamamlandı!',
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _currentIndex = 0;
                _isFlipped = false;
              });
            },
            child: const Text('Tekrar Çalış'),
          ),
        ],
      ),
    );
  }
}