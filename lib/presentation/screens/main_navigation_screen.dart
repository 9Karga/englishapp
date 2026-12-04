import 'package:flutter/material.dart';
import '../../domain/repositories/word_repository.dart';
import 'dictionary_screen.dart';
import 'practice_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final WordRepository repository;

  const MainNavigationScreen({super.key, required this.repository});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Her sekme değişiminde güncel verilerin yüklenmesi için ekran listesi:
    final List<Widget> screens = [
      PracticeScreen(repository: widget.repository),
      DictionaryScreen(repository: widget.repository),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        backgroundColor: const Color(0xFF1E1E1E),
        selectedItemColor: Colors.tealAccent,
        unselectedItemColor: Colors.white54,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.style_rounded),
            label: 'Pratik',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Sözlüğüm',
          ),
        ],
      ),
    );
  }
}