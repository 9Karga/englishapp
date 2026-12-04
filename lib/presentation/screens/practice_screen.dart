import 'package:flutter/material.dart';
import '../../data/datasources/seed_vocabulary.dart';
import '../../domain/models/word_model.dart';
import '../../domain/repositories/word_repository.dart';
import '../../domain/services/srs_calculator.dart';
import '../../services/tts_service.dart';
import '../widgets/fill_blank_widget.dart';
import '../widgets/flashcard_widget.dart';

class PracticeScreen extends StatefulWidget {
  final WordRepository repository;

  const PracticeScreen({super.key, required this.repository});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final AudioService _audioService = FlutterTtsService();
  final SrsCalculator _srsCalculator = SrsCalculator();

  List<WordModel> _wordList = [];
  String _selectedCategory = 'Tümü';
  bool _isLoading = true;
  int _currentIndex = 0;
  bool _isFlipped = false;

  final List<String> _categories = ['Tümü', ...SeedVocabulary.categories];

  @override
  void initState() {
    super.initState();
    _loadDueWords();
  }

  Future<void> _loadDueWords() async {
    setState(() => _isLoading = true);
    final words = await widget.repository.getDueWords(category: _selectedCategory);
    setState(() {
      _wordList = words;
      _currentIndex = 0;
      _isFlipped = false;
      _isLoading = false;
    });
  }

  Future<void> _loadAllWordsForPractice() async {
    setState(() => _isLoading = true);
    final allWords = await widget.repository.getAllWords();
    final filtered = _selectedCategory == 'Tümü'
        ? allWords
        : allWords.where((w) => w.category == _selectedCategory).toList();

    setState(() {
      _wordList = filtered;
      _currentIndex = 0;
      _isFlipped = false;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _audioService.stop();
    super.dispose();
  }

  void _flipCard() {
    setState(() => _isFlipped = !_isFlipped);
  }

  Future<void> _handleReview(ReviewQuality quality) async {
    final currentWord = _wordList[_currentIndex];
    final updatedWord = _srsCalculator.calculateNextReview(currentWord, quality);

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
      body: Column(
        children: [
          // Kategori Seçim Şeridi:
          SizedBox(
            height: 56,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    selectedColor: Colors.tealAccent,
                    backgroundColor: const Color(0xFF1E1E1E),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white70,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedCategory = category);
                      _loadDueWords();
                    },
                  ),
                );
              },
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
                  : (isCompleted ? _buildCompletedView() : _buildPracticeView()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPracticeView() {
    final currentWord = _wordList[_currentIndex];
    final bool isFillBlankMode = currentWord.repetitionCount >= 2;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        Text(
          '${_currentIndex + 1} / ${_wordList.length}',
          style: const TextStyle(color: Colors.white54, fontSize: 16),
        ),
        const SizedBox(height: 16),
        if (isFillBlankMode)
          FillBlankWidget(
            key: ValueKey(currentWord.id + _currentIndex.toString()),
            word: currentWord,
            onCompleted: _handleReview,
          )
        else ...[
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
      child: Padding(
        padding: const EdgeInsets.only(top: 60.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.tealAccent, size: 80),
            const SizedBox(height: 16),
            Text(
              '$_selectedCategory Kategorisi Tamamlandı!',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bu kategoride tekrar zamanı gelmiş kelime kalmadı.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.tealAccent,
                foregroundColor: Colors.black,
              ),
              onPressed: _loadAllWordsForPractice,
              child: const Text('Bu Kategoriyi Serbest Çalış'),
            ),
          ],
        ),
      ),
    );
  }
}