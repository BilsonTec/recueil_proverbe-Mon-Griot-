import 'dart:math' show pi;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../database/database_helper.dart';
import '../models/proverbe.dart';
import '../widgets/motifs_africains.dart';

class FavorisScreen extends StatefulWidget {
  /// Optionnel : permet le bouton « Découvrir les proverbes » quand la liste
  /// est vide (0 accueil, 1 proverbes, 2 favoris, 3 quiz)
  final void Function(int)? onAllerVers;
  const FavorisScreen({super.key, this.onAllerVers});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  static const _marron = Palette.marron;
  static const _creme = Palette.creme;
  static const _gris = Palette.gris;

  final _db = DatabaseHelper.instance;
  List<Proverbe> _favoris = [];
  bool _charge = false;

  /// Proverbes dont la signification est dépliée
  final Set<int> _ouverts = {};

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final l = await _db.listerFavoris();
    if (!mounted) return;
    setState(() {
      _favoris = l;
      _charge = true;
    });
  }

  // ---------- Actions ----------

  Future<void> _retirer(Proverbe p) async {
    HapticFeedback.lightImpact();
    final id = p.idProverbe!;
    // On retire la ligne tout de suite (obligatoire pour le glissement)
    setState(() {
      _favoris.remove(p);
      _ouverts.remove(id);
    });
    await _db.basculerFavori(id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Retiré des favoris'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _marron,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'Annuler',
          textColor: Palette.soleil,
          onPressed: () async {
            await _db.basculerFavori(id); // remet en favori
            await _charger();
          },
        ),
      ));
  }

  void _basculerOuvert(Proverbe p) {
    HapticFeedback.selectionClick();
    final id = p.idProverbe!;
    setState(() {
      if (!_ouverts.remove(id)) _ouverts.add(id);
    });
  }

  void _partager(Proverbe p) {
    SharePlus.instance.share(ShareParams(
      text: '« ${p.texte} »\n\nSens : ${p.signification}\n\n— Mon Griot',
    ));
  }

  // ====================== BUILD ======================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _creme,
      body: Stack(
        children: [
          // Motif africain en fond de page
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: FondAfricainPainter()),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _header(_favoris.length),
                Expanded(
                  child: !_charge
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: Palette.terre, strokeWidth: 3),
                        )
                      : _favoris.isEmpty
                          ? _vide()
                          : _liste(_favoris),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================== TITRE ======================

  Widget _header(int n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Favoris',
                style: TextStyle(
                  fontFamily: 'ArchivoBlack',
                  fontSize: 32,
                  color: _marron,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '$n',
                  style: const TextStyle(
                    fontFamily: 'ArchivoBlack',
                    fontSize: 17,
                    color: Palette.ocre,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Vos proverbes préférés',
            style: TextStyle(fontSize: 13.5, color: _gris),
          ),
        ],
      ),
    );
  }

  // ====================== ÉTAT VIDE ======================

  Widget _vide() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 90),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border_rounded,
                size: 64, color: Palette.terre.withValues(alpha: 0.85)),
            const SizedBox(height: 16),
            const Text(
              'Pas encore de favoris',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'ArchivoBlack',
                fontSize: 20,
                color: _marron,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Touchez le cœur d\'un proverbe\npour le retrouver ici.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.5, height: 1.4, color: _gris),
            ),
            if (widget.onAllerVers != null) ...[
              const SizedBox(height: 18),
              TextButton.icon(
                onPressed: () => widget.onAllerVers!.call(1),
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                label: const Text('Découvrir les proverbes'),
                style: TextButton.styleFrom(
                  foregroundColor: Palette.terre,
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ====================== LISTE ======================

  Widget _liste(List<Proverbe> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 40),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        thickness: 1,
        color: _marron.withValues(alpha: 0.10),
      ),
      itemBuilder: (_, i) => _ligne(items[i]),
    );
  }

  /// Petit losange ocre (puce du motif)
  Widget _losange() => Transform.rotate(
        angle: pi / 4,
        child: Container(width: 7, height: 7, color: Palette.ocre),
      );

  Widget _ligne(Proverbe p) {
    final ouvert = _ouverts.contains(p.idProverbe);

    return Dismissible(
      key: ValueKey(p.idProverbe),
      direction: DismissDirection.endToStart, // glisser vers la gauche
      onDismissed: (_) => _retirer(p),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 12),
        color: Palette.terre.withValues(alpha: 0.92),
        child: const Icon(Icons.favorite_border_rounded,
            color: Colors.white, size: 26),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _basculerOuvert(p),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        p.texte,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: _marron,
                        ),
                      ),
                    ),
                    // Cœur plein : toucher pour retirer des favoris
                    IconButton(
                      onPressed: () => _retirer(p),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 42, minHeight: 42),
                      icon: const Icon(Icons.favorite_rounded,
                          color: Palette.terre, size: 23),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _losange(),
                    const SizedBox(width: 8),
                    Text(
                      p.langue,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _gris,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      ouvert ? 'Masquer le sens' : 'Voir le sens',
                      style: const TextStyle(fontSize: 12.5, color: _gris),
                    ),
                    const SizedBox(width: 2),
                    AnimatedRotation(
                      turns: ouvert ? 0.5 : 0,
                      duration: const Duration(milliseconds: 250),
                      child: const Icon(Icons.expand_more_rounded,
                          size: 20, color: _gris),
                    ),
                  ],
                ),
                // Signification qui se déplie en douceur
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: ouvert
                      ? Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SIGNIFICATION',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                  color: Palette.terre,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                p.signification,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  height: 1.5,
                                  color: Color(0xFF5C4A42),
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: () => _partager(p),
                                icon: const Icon(Icons.share_outlined,
                                    size: 18),
                                label: const Text('Partager'),
                                style: TextButton.styleFrom(
                                  foregroundColor: _marron,
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.centerLeft,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  textStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}