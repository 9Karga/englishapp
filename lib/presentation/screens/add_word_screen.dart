import 'package:flutter/material.dart';
import '../../data/datasources/seed_vocabulary.dart';
import '../../domain/models/word_model.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  // Formu kontrol etmek için benzersiz anahtar:
  final _formKey = GlobalKey<FormState>();

  // Metin kutularındaki yazıları okumak için kontrolcüler:
  final _englishController = TextEditingController();
  final _turkishController = TextEditingController();
  final _sentenceController = TextEditingController();
  // Varsayılan seçili kategori:
  String _selectedCategory = SeedVocabulary.categories.first;

  // Sayfa kapatıldığında kontrolcüleri RAM'den temizle:
  @override
  void dispose() {
    _englishController.dispose();
    _turkishController.dispose();
    _sentenceController.dispose();
    super.dispose();
  }

  void _saveWord() {
    // 1. Tüm kutucuklardaki validator kurallarını çalıştır:
    if (_formKey.currentState!.validate()) {
      // 2. Kurallar geçtiyse yeni bir WordModel nesnesi oluştur:
      final newWord = WordModel(
        // O anki milisaniye değerini benzersiz kimlik (id) olarak kullanıyoruz:
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        english: _englishController.text.trim(), // .trim() başındaki/sonundaki gereksiz boşlukları siler
        turkish: _turkishController.text.trim(),
        exampleSentence: _sentenceController.text.trim(),
        nextReviewDate: DateTime.now(),
      );

      // 3. Bu sayfayı kapat ve oluşturduğumuz 'newWord' nesnesini önceki sayfaya gönder:
      Navigator.pop(context, newWord);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Yeni Kelime Ekle'),
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      // SingleChildScrollView: Klavye açıldığında ekranın taşmasını ( sarı-siyah hata şeridini) önler
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, // Elemanları yatayda tam genişliğe yay
            children: [DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              dropdownColor: const Color(0xFF1E1E1E),
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                labelText: 'Kategori',
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: SeedVocabulary.categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _englishController,
                label: 'İngilizce Kelime',
                hint: 'Örn: Ubiquitous',
                validatorMessage: 'Lütfen İngilizce kelimeyi girin',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _turkishController,
                label: 'Türkçe Anlamı',
                hint: 'Örn: Her yerde bulunan',
                validatorMessage: 'Lütfen Türkçe anlamını girin',
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _sentenceController,
                label: 'Örnek Cümle',
                hint: 'Örn: Smartphones have become ubiquitous.',
                validatorMessage: 'Lütfen örnek bir cümle yazın',
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveWord,
                  child: const Text(
                    'Kelimeyi Kaydet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

  }

  // Tekrar eden TextFormField tasarımını tek metotta topladık:
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String validatorMessage,
    int maxLines = 1, // Varsayılan değer: Belirtilmezse 1 satır
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white30),
        filled: true,
        fillColor: const Color(0xFF1E1E1E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.tealAccent),
        ),
      ),
      validator: (value) {
        // value null ise veya boşluklar temizlendikten sonra içi boşsa hata mesajı döndür:
        if (value == null || value.trim().isEmpty) {
          return validatorMessage;
        }
        return null; // Hata yok
      },
    );
  }
}