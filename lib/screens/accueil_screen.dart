import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../data/proverbes_temp.dart';
import '../models/proverbe.dart';
import '../widgets/motifs_africains.dart';
import 'stories_screen.dart';

class AccueilScreen extends StatefulWidget {
  /// Appelée pour changer d'onglet (0 accueil, 1 proverbes, 2 favoris, 3 quiz)
  final void Function(int)? onAllerVers;
  const AccueilScreen({super.key, this.onAllerVers});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen>
    with SingleTickerProviderStateMixin {
  static const _marron = Palette.marron;
  static const _ocre = Palette.ocre;
  static const _creme = Palette.creme;
  static const _gris = Palette.gris;

  final _hasard = Random();
  late final AnimationController _flip;
  late Proverbe _courant;
  bool _modeJour = true;
  bool _occupe = false;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _courant = _proverbeDuJour();
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  Proverbe _proverbeDuJour() {
    final jours = DateTime.now().difference(DateTime(2026, 1, 1)).inDays;
    return proverbesTemp[jours % proverbesTemp.length];
  }

  String _dateCourte() {
    const jours = ['Lun.', 'Mar.', 'Mer.', 'Jeu.', 'Ven.', 'Sam.', 'Dim.'];
    const mois = [
      'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août',
      'sept.', 'oct.', 'nov.', 'déc.'
    ];
    final n = DateTime.now();
    return '${jours[n.weekday - 1]} ${n.day} ${mois[n.month - 1]}';
  }

  void _retourner() {
    if (_flip.isAnimating) return;
    _flip.value > 0.5 ? _flip.reverse() : _flip.forward();
  }

  Future<void> _changer(Proverbe nouveau, bool modeJour) async {
    if (_occupe) return;
    _occupe = true;
    if (_flip.value > 0) await _flip.reverse();
    if (!mounted) return;
    setState(() {
      _courant = nouveau;
      _modeJour = modeJour;
    });
    _occupe = false;
  }

  void _autreProverbe() {
    HapticFeedback.selectionClick();
    Proverbe p;
    do {
      p = proverbesTemp[_hasard.nextInt(proverbesTemp.length)];
    } while (p == _courant && proverbesTemp.length > 1);
    _changer(p, false);
  }

  void _basculerFavori() {
    HapticFeedback.lightImpact();
    setState(() => _courant.favori = _courant.favori == 1 ? 0 : 1);
  }

  void _partager() {
    SharePlus.instance.share(ShareParams(
      text:
          '« ${_courant.texte} »\n\nSens : ${_courant.signification}\n\n— Mon Griot',
    ));
  }

  void _ouvrirStories() {
    HapticFeedback.selectionClick();
    final debut = proverbesTemp.indexOf(_courant);
    Navigator.of(context)
        .push(PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 350),
          pageBuilder: (_, __, ___) =>
              StoriesScreen(debut: debut < 0 ? 0 : debut),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ))
        .then((_) {
      if (mounted) setState(() {}); // favoris modifiés dans les stories
    });
  }

  // ====================== BUILD ======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _creme, // fond uni
      body: Column(
        children: [
          _header(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final hCarte = (c.maxHeight * 0.40).clamp(250.0, 340.0);
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _entete(),
                          const SizedBox(height: 14),
                          SizedBox(
                            height: hCarte,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 380),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(
                                opacity: anim,
                                child: ScaleTransition(
                                  scale: Tween(begin: 0.96, end: 1.0)
                                      .animate(anim),
                                  child: child,
                                ),
                              ),
                              child: KeyedSubtree(
                                key: ValueKey(_courant.texte),
                                child: _carte(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _actions(),
                          const SizedBox(height: 26),
                          const Text(
                            'Découvrir',
                            style: TextStyle(
                              fontFamily: 'ArchivoBlack',
                              fontSize: 18,
                              color: _marron,
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 116,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _tuile(
                                    titre: 'Quiz',
                                    sousTitre: 'Testez-vous',
                                    icone: Icons.lightbulb_rounded,
                                    degrade: const [
                                      Palette.vert,
                                      Color(0xFF47886B)
                                    ],
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      widget.onAllerVers?.call(3);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _tuile(
                                    titre: 'Stories',
                                    sousTitre: 'Faites défiler',
                                    icone: Icons.auto_stories_rounded,
                                    degrade: const [
                                      Palette.terre,
                                      Palette.ocre
                                    ],
                                    onTap: _ouvrirStories,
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
              },
            ),
          ),
        ],
      ),
    );
  }

  // ====================== HEADER ======================

  Widget _header() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
        boxShadow: [
          BoxShadow(
            color: _marron.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _marron.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Image.asset('assets/logo_transparent.png', height: 48),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Mon Griot',
                      style: TextStyle(
                        fontFamily: 'ArchivoBlack',
                        fontSize: 21,
                        color: _marron,
                      ),
                    ),
                    Text(
                      'La sagesse de chez nous',
                      style: TextStyle(fontSize: 12.5, color: _gris),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Palette.terre.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today_rounded,
                        size: 14, color: Palette.terre),
                    const SizedBox(width: 6),
                    Text(
                      _dateCourte(),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Palette.terre,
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

  // ====================== TITRE DE SECTION ======================

  Widget _entete() {
    return Row(
      children: [
        Expanded(
          child: Text(
            _modeJour ? 'Proverbe du jour' : 'Au hasard',
            style: const TextStyle(
              fontFamily: 'ArchivoBlack',
              fontSize: 25,
              color: _marron,
            ),
          ),
        ),
        if (!_modeJour)
          TextButton.icon(
            onPressed: () => _changer(_proverbeDuJour(), true),
            icon: const Icon(Icons.today_outlined, size: 18),
            label: const Text('Du jour'),
            style: TextButton.styleFrom(foregroundColor: Palette.terre),
          ),
      ],
    );
  }

  // ====================== ACTIONS ======================

  Widget _actions() {
    return Row(
      children: [
        _boutonRond(
          _courant.favori == 1
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          _courant.favori == 1 ? Palette.terre : _marron,
          _basculerFavori,
        ),
        const SizedBox(width: 10),
        _boutonRond(Icons.share_outlined, _marron, _partager),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            onPressed: _autreProverbe,
            icon: const Icon(Icons.shuffle_rounded, size: 20),
            label: const Text('Autre proverbe'),
            style: FilledButton.styleFrom(
              backgroundColor: _marron,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _boutonRond(IconData icone, Color couleur, VoidCallback onTap) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _marron.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(icone, color: couleur, size: 23),
      ),
    );
  }

  // ====================== TUILES QUIZ / STORIES ======================

  Widget _tuile({
    required String titre,
    required String sousTitre,
    required IconData icone,
    required List<Color> degrade,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: degrade.first.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: degrade,
              ),
            ),
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: LosangesPainter(
                        couleur: Colors.white.withValues(alpha: 0.10),
                        pas: 36,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CustomPaint(
                      size: const Size(90, 90),
                      painter: CerclesCoinPainter(
                        couleur: Colors.white.withValues(alpha: 0.16),
                        echelle: 0.8,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                shape: BoxShape.circle,
                              ),
                              child:
                                  Icon(icone, color: Colors.white, size: 21),
                            ),
                            const Icon(Icons.arrow_outward_rounded,
                                color: Colors.white, size: 20),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          titre,
                          style: const TextStyle(
                            fontFamily: 'ArchivoBlack',
                            fontSize: 19,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          sousTitre,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ====================== CARTE RETOURNABLE ======================

  Widget _carte() {
    return GestureDetector(
      onTap: _retourner,
      onHorizontalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0).abs() > 300) _autreProverbe();
      },
      child: AnimatedBuilder(
        animation: _flip,
        builder: (context, _) {
          final angle = _flip.value * pi;
          final verso = angle > pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: verso
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(pi),
                    child: _faceVerso(),
                  )
                : _faceRecto(),
          );
        },
      ),
    );
  }

  Widget _faceRecto() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _marron.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Container(
          color: Colors.white,
          child: Column(
            children: [
              // Frise colorée en haut de la carte
              const SizedBox(
                height: 16,
                width: double.infinity,
                child: CustomPaint(painter: FrisePainter()),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(Icons.format_quote_rounded,
                            size: 42, color: Palette.terre),
                      ),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            child: Text(
                              _courant.texte,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                height: 1.38,
                                fontWeight: FontWeight.w600,
                                color: _marron,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Palette.vert.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _courant.langue,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Palette.vert,
                              ),
                            ),
                          ),
                          const Text(
                            'Touchez pour le sens',
                            style: TextStyle(fontSize: 12, color: _gris),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faceVerso() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _marron.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(child: Container(color: _marron)),
            Positioned.fill(
              child: CustomPaint(
                painter: LosangesPainter(
                  couleur: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            Column(
              children: [
                const SizedBox(
                  height: 16,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: FrisePainter(
                      couleurs: [Palette.soleil, Palette.ocre, Palette.terre],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
                    child: Column(
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Signification',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Palette.soleil,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              child: Text(
                                _courant.signification,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 20,
                                  height: 1.42,
                                  color: _creme,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Touchez pour retourner',
                            style: TextStyle(
                                fontSize: 12, color: Palette.soleil),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}