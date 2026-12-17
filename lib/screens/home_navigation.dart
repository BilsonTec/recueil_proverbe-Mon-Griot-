import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'accueil_screen.dart';
import 'liste_screen.dart';
import 'favoris_screen.dart';
import 'quiz_screen.dart';

class HomeNavigation extends StatefulWidget {
  const HomeNavigation({super.key});

  @override
  State<HomeNavigation> createState() => _HomeNavigationState();
}

class _HomeNavigationState extends State<HomeNavigation> {
  int _index = 0;

  void _allerVers(int i) {
    if (i != _index) {
      HapticFeedback.selectionClick();
      setState(() => _index = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      AccueilScreen(onAllerVers: _allerVers),
      const ListeScreen(),
      const FavorisScreen(),
      QuizScreen(onAllerVers: (i) => setState(() => _index = i)),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(_index),
          child: pages[_index],
        ),
      ),
      bottomNavigationBar: BarreNavigation(
        index: _index,
        onTap: _allerVers,
      ),
    );
  }
}

class _Onglet {
  final IconData icone;
  final IconData iconePleine;
  final String titre;
  const _Onglet(this.icone, this.iconePleine, this.titre);
}

class BarreNavigation extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const BarreNavigation({super.key, required this.index, required this.onTap});

  static const _marron = Color(0xFF6D4C41);
  static const _ocre = Color(0xFFE08E2B);
  static const _gris = Color(0xFFA1908A);

  static const _onglets = [
    _Onglet(Icons.home_outlined, Icons.home_rounded, 'Accueil'),
    _Onglet(Icons.menu_book_outlined, Icons.menu_book_rounded, 'Proverbes'),
    _Onglet(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Favoris'),
    _Onglet(Icons.lightbulb_outline_rounded, Icons.lightbulb_rounded, 'Quiz'),
  ];

  @override
  Widget build(BuildContext context) {
    final n = _onglets.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(n, (i) {
              final actif = i == index;
              final onglet = _onglets[i];
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: TweenAnimationBuilder<Color?>(
                    duration: const Duration(milliseconds: 250),
                    tween: ColorTween(
                      end: actif ? _marron : _gris,
                    ),
                    builder: (context, couleur, _) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOutBack,
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: actif
                                  ? _ocre.withValues(alpha: 0.14)
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              actif ? onglet.iconePleine : onglet.icone,
                              size: 24,
                              color: couleur,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            onglet.titre,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight:
                                  actif ? FontWeight.w700 : FontWeight.w500,
                              color: couleur,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}