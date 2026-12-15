import 'package:flutter/material.dart';

import 'screens/accueil_screen.dart';
import 'screens/favoris_screen.dart';
import 'screens/liste_screen.dart';
import 'screens/quiz_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProverbesApp());
}

class ProverbesApp extends StatelessWidget {
  const ProverbesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const forest = Color(0xFF245B4A);
    return MaterialApp(
      title: 'Proverbes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          surface: const Color(0xFFF7F6F1),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F6F1),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F6F1),
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Color(0xFF20352D),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
      ),
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _selectedIndex = 0;

  void _openQuiz() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const QuizScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      AccueilScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
        onOpenQuiz: _openQuiz,
      ),
      const ListeScreen(),
      const FavorisScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Proverbes',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
        ],
      ),
    );
  }
}
