import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../database/database_helper.dart';
import '../models/proverbe.dart';
import '../widgets/motifs_africains.dart';

class StoriesScreen extends StatefulWidget {
  /// Identifiant du proverbe par lequel commencer (null = le premier)
  final int? debutId;
  const StoriesScreen({super.key, this.debutId});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen>
    with SingleTickerProviderStateMixin {
  // Un dégradé par story, qui tourne en boucle
  static const _fonds = [
    [Palette.marron, Color(0xFF8D6E63)],
    [Palette.vert, Color(0xFF47886B)],
    [Palette.terre, Palette.ocre],
    [Palette.indigo, Color(0xFF3D5A8C)],
  ];

  final _db = DatabaseHelper.instance;
  late final AnimationController _prog;
  List<Proverbe> _proverbes = [];
  bool _charge = false;
  int _i = 0;

  @override
  void initState() {
    super.initState();
    _prog = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) _suivant();
      });
    _charger();
  }

  Future<void> _charger() async {
    final l = await _db.listerProverbes();
    if (!mounted) return;
    if (l.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final debut = widget.debutId == null
        ? 0
        : l.indexWhere((p) => p.idProverbe == widget.debutId);
    setState(() {
      _proverbes = l;
      _i = debut < 0 ? 0 : debut;
      _charge = true;
    });
    _prog.forward(from: 0);
  }

  @override
  void dispose() {
    _prog.dispose();
    super.dispose();
  }

  void _suivant() {
    if (!mounted) return;
    if (_i < _proverbes.length - 1) {
      setState(() => _i++);
      _prog.forward(from: 0);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _precedent() {
    if (_i > 0) setState(() => _i--);
    _prog.forward(from: 0);
  }

  Future<void> _basculerFavori(Proverbe p) async {
    HapticFeedback.lightImpact();
    await _db.basculerFavori(p.idProverbe!);
    if (!mounted) return;
    setState(() => p.favori = p.favori == 1 ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    if (!_charge) {
      return const Scaffold(
        backgroundColor: Palette.marron,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      );
    }

    final p = _proverbes[_i];
    final fond = _fonds[_i % _fonds.length];
    final largeur = MediaQuery.sizeOf(context).width;

    // Icônes claires sur le fond coloré des stories
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Toucher le tiers gauche = précédent, le reste = suivant
          onTapUp: (d) =>
              d.localPosition.dx < largeur / 3 ? _precedent() : _suivant(),
          // Maintenir le doigt = pause
          onLongPressStart: (_) => _prog.stop(),
          onLongPressEnd: (_) => _prog.forward(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: fond,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: LosangesPainter(
                      couleur: Colors.white.withValues(alpha: 0.07),
                      pas: 52,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CustomPaint(
                    size: const Size(220, 220),
                    painter: CerclesCoinPainter(
                      couleur: Colors.white.withValues(alpha: 0.12),
                      echelle: 1.7,
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      _barres(),
                      _entete(),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: KeyedSubtree(
                            key: ValueKey(_i),
                            child: _contenu(p),
                          ),
                        ),
                      ),
                      _pied(p),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _barres() {
    // Avec beaucoup de proverbes, les barres sont plus serrées
    final marge = _proverbes.length > 15 ? 1.0 : 2.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: AnimatedBuilder(
        animation: _prog,
        builder: (context, _) => Row(
          children: List.generate(_proverbes.length, (i) {
            final valeur = i < _i ? 1.0 : (i == _i ? _prog.value : 0.0);
            return Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: marge),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: valeur,
                    minHeight: 3.5,
                    backgroundColor: Colors.white.withValues(alpha: 0.28),
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _entete() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 6, 0),
      child: Row(
        children: [
          Image.asset('assets/logo_transparent.png', height: 30),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Mon Griot',
              style: TextStyle(
                fontFamily: 'ArchivoBlack',
                fontSize: 15,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _contenu(Proverbe p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.format_quote_rounded,
                  size: 46, color: Palette.soleil),
              const SizedBox(height: 8),
              Text(
                p.texte,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 22),
              // La signification apparaît un instant après le proverbe
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 1400),
                curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
                builder: (context, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - v)),
                    child: child,
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(
                      height: 10,
                      width: 90,
                      child: CustomPaint(
                        painter: FrisePainter(
                          couleurs: [
                            Palette.soleil,
                            Palette.creme,
                            Palette.ocre
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      p.signification,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.5,
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        p.langue,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pied(Proverbe p) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: () => _basculerFavori(p),
            icon: Icon(
              p.favori == 1
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 18),
          IconButton(
            onPressed: () => SharePlus.instance.share(ShareParams(
              text:
                  '« ${p.texte} »\n\nSens : ${p.signification}\n\n— Mon Griot',
            )),
            icon:
                const Icon(Icons.share_outlined, color: Colors.white, size: 26),
          ),
        ],
      ),
    );
  }
}