import 'package:flutter/material.dart';
import '../../data/datasources/seed_vocabulary.dart';
import '../../domain/models/word_model.dart';
import '../../domain/repositories/word_repository.dart';
import '../../services/tts_service.dart';
import 'add_word_screen.dart';

class DictionaryScreen extends StatefulWidget {
  final WordRepository repository;

  const DictionaryScreen({super.key, required this.repository});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final AudioService _audioService = FlutterTtsService();
  List<WordModel> _allWords = [];
  String _selectedCategory = 'Tümü';
  bool _isLoading = true;

  // 'Tümü' seçeneğini listenin en başına ekliyoruz:
  final List<String> _filterCategories = ['Tümü', ...SeedVocabulary.categories];

  @override
  void initState() {
    super.initState();
    _loadWords();
  }

  Future<void> _loadWords() async {
    setState(() => _isLoading = true);
    final words = await widget.repository.getAllWords();
    setState(() {
      _allWords = words;
      _isLoading = false;
    });
  }

  Future<void> _deleteWord(WordModel word) async {
    await widget.repository.deleteWord(word.id);
    await _loadWords();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${word.english}" silindi.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _navigateToAddWord() async {
    final newWord = await Navigator.push<WordModel>(
      context,
      MaterialPageRoute(builder: (context) => const AddWordScreen()),
    );

    if (newWord != null) {
      await widget.repository.insertWord(newWord);
      await _loadWords();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Seçili kategoriye göre listeyi süz:
    final filteredWords = _selectedCategory == 'Tümü'
        ? _allWords
        : _allWords.where((w) => w.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text('Sözlüğüm (${filteredWords.length})'),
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
      body: Column(
        children: [
          // Yatay kaydırılabilir kategori çipleri:
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _filterCategories.length,
              itemBuilder: (context, index) {
                final category = _filterCategories[index];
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
                    },
                  ),
                );
              },
            ),
          ),

          // Kelime Listesi:
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
                : filteredWords.isEmpty
                ? const Center(
              child: Text(
                'Bu kategoride henüz kelime yok.',
                style: TextStyle(color: Colors.white54),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
              itemCount: filteredWords.length,
              itemBuilder: (context, index) {
                final word = filteredWords[index];
                return _buildWordTile(word);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordTile(WordModel word) {
    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    word.english,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Kategori Rozeti:
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.tealAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    word.category,
                    style: const TextStyle(color: Colors.tealAccent, fontSize: 11),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up_rounded, color: Colors.white70, size: 22),
                  onPressed: () => _audioService.speak(word.english),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                  onPressed: () => _deleteWord(word),
                ),
              ],
            ),
            Text(
              word.turkish,
              style: const TextStyle(color: Colors.amberAccent, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Text(
              '"${word.exampleSentence}"',
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}