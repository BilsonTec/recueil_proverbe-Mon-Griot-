import 'dart:math' show pi;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../database/database_helper.dart';
import '../models/proverbe.dart';
import '../widgets/motifs_africains.dart';
import 'formulaire_screen.dart';

class ListeScreen extends StatefulWidget {
  const ListeScreen({super.key});

  @override
  State<ListeScreen> createState() => _ListeScreenState();
}

class _ListeScreenState extends State<ListeScreen> {
  static const _marron = Palette.marron;
  static const _creme = Palette.creme;
  static const _gris = Palette.gris;

  final _db = DatabaseHelper.instance;
  final _recherche = TextEditingController();
  List<Proverbe> _tous = [];
  bool _charge = false;
  String _filtre = 'Tous'; // 'Tous', 'Favoris' ou une origine (Baoulé, Ghana...)

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  // ---------- Données ----------

  Future<void> _charger() async {
    final l = await _db.listerProverbes();
    if (!mounted) return;
    setState(() {
      _tous = l;
      _charge = true;
    });
  }

  List<String> get _origines {
    final l = _tous.map((p) => p.langue).toSet().toList()..sort();
    return l;
  }

  List<Proverbe> get _resultats {
    final q = _recherche.text.trim().toLowerCase();
    return _tous.where((p) {
      if (_filtre == 'Favoris' && p.favori != 1) return false;
      if (_filtre != 'Tous' && _filtre != 'Favoris' && p.langue != _filtre) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.texte.toLowerCase().contains(q) ||
          p.signification.toLowerCase().contains(q) ||
          p.langue.toLowerCase().contains(q);
    }).toList();
  }

  // ---------- Actions ----------

  Future<T?> _ouvrir<T>(Widget page) {
    return Navigator.of(context).push<T>(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, anim, __, child) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.04), end: Offset.zero)
              .animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    ));
  }

  Future<void> _ajouter() async {
    final ok = await _ouvrir<bool>(const FormulaireScreen());
    if (ok != true || !mounted) return;
    await _charger();
    _message('Proverbe ajouté');
  }

  Future<void> _modifier(Proverbe p) async {
    final ok = await _ouvrir<bool>(FormulaireScreen(proverbe: p));
    if (ok != true || !mounted) return;
    await _charger();
    _message('Proverbe modifié');
  }

  Future<void> _basculerFavori(Proverbe p) async {
    HapticFeedback.lightImpact();
    await _db.basculerFavori(p.idProverbe!);
    if (!mounted) return;
    setState(() => p.favori = p.favori == 1 ? 0 : 1);
  }

  void _partager(Proverbe p) {
    SharePlus.instance.share(ShareParams(
      text: '« ${p.texte} »\n\nSens : ${p.signification}\n\n— Mon Griot',
    ));
  }

  /// RG7 : la suppression est définitive et demande une confirmation
  Future<bool> _confirmerSuppression() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _creme,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Supprimer ce proverbe ?',
          style: TextStyle(
            fontFamily: 'ArchivoBlack',
            fontSize: 18,
            color: _marron,
          ),
        ),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: _gris),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Palette.terre),
            child: const Text('Supprimer',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _supprimer(Proverbe p) async {
    if (!await _confirmerSuppression() || !mounted) return;
    await _db.supprimerProverbe(p.idProverbe!);
    await _charger();
    _message('Proverbe supprimé');
  }

  void _message(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(texte),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _marron,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(seconds: 2),
      ));
  }

  // ====================== BUILD ======================

  @override
  Widget build(BuildContext context) {
    // Si l'origine filtrée n'existe plus (dernier proverbe supprimé)
    if (_filtre != 'Tous' &&
        _filtre != 'Favoris' &&
        !_origines.contains(_filtre)) {
      _filtre = 'Tous';
    }
    final resultats = _resultats;

    return Scaffold(
      backgroundColor: _creme,
      floatingActionButton: FloatingActionButton(
        onPressed: _ajouter,
        backgroundColor: Palette.terre,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: const CircleBorder(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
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
                _header(),
                _filtres(),
                Expanded(
                  child: !_charge
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: Palette.terre, strokeWidth: 3),
                        )
                      : resultats.isEmpty
                          ? _vide()
                          : _liste(resultats),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================== TITRE + RECHERCHE ======================

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Proverbes',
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
                  '${_tous.length}',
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
            'Votre recueil de sagesse',
            style: TextStyle(fontSize: 13.5, color: _gris),
          ),
          const SizedBox(height: 10),
          // Recherche : simple ligne, sans boîte
          TextField(
            controller: _recherche,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 16, color: _marron),
            decoration: InputDecoration(
              isDense: true,
              hintText: 'Rechercher un proverbe…',
              hintStyle: const TextStyle(color: _gris),
              prefixIcon: const Icon(Icons.search_rounded, color: _gris),
              prefixIconConstraints: const BoxConstraints(minWidth: 34),
              suffixIcon: _recherche.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: _gris, size: 20),
                      onPressed: () {
                        _recherche.clear();
                        setState(() {});
                      },
                    ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: UnderlineInputBorder(
                borderSide: BorderSide(color: _marron.withValues(alpha: 0.25)),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: _marron.withValues(alpha: 0.25)),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Palette.terre, width: 1.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================== FILTRES (onglets en texte) ======================

  Widget _filtres() {
    final items = ['Tous', 'Favoris', ..._origines];
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 24),
        itemBuilder: (_, i) {
          final f = items[i];
          final actif = f == _filtre;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _filtre = f);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  f,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: actif ? FontWeight.w800 : FontWeight.w500,
                    color: actif ? _marron : _gris,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 3,
                  width: actif ? 24 : 0,
                  decoration: BoxDecoration(
                    color: Palette.terre,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ====================== LISTE (sans cartes) ======================

  Widget _liste(List<Proverbe> items) {
    return ListView.separated(
      // Marge en bas pour que le bouton + ne cache pas le dernier proverbe
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 110),
      itemCount: items.length,
      separatorBuilder: (_, __) => Divider(
          height: 1, thickness: 1, color: _marron.withValues(alpha: 0.10)),
      itemBuilder: (_, i) => _ligne(items[i]),
    );
  }

  Widget _vide() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 80),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 56, color: Palette.ocre.withValues(alpha: 0.8)),
            const SizedBox(height: 14),
            const Text(
              'Aucun proverbe trouvé',
              style: TextStyle(
                fontFamily: 'ArchivoBlack',
                fontSize: 18,
                color: _marron,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Essayez un autre mot, ou ajoutez un proverbe.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: _gris),
            ),
          ],
        ),
      ),
    );
  }

  /// Petit losange ocre (puce du motif)
  Widget _losange() => Transform.rotate(
        angle: pi / 4,
        child: Container(width: 7, height: 7, color: Palette.ocre),
      );

  Widget _ligne(Proverbe p) {
    return Dismissible(
      key: ValueKey(p.idProverbe),
      direction: DismissDirection.endToStart, // glisser vers la gauche
      confirmDismiss: (_) => _confirmerSuppression(),
      onDismissed: (_) {
        // On retire la ligne tout de suite, puis on supprime dans la base
        setState(() => _tous.remove(p));
        _db.supprimerProverbe(p.idProverbe!);
        _message('Proverbe supprimé');
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 12),
        color: Palette.terre.withValues(alpha: 0.92),
        child: const Icon(Icons.delete_outline_rounded,
            color: Colors.white, size: 26),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _ouvrirFiche(p),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.texte,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                          color: _marron,
                        ),
                      ),
                      const SizedBox(height: 9),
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
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _basculerFavori(p),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 42, minHeight: 42),
                  icon: Icon(
                    p.favori == 1
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: p.favori == 1 ? Palette.terre : _gris,
                    size: 23,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ====================== FICHE DÉTAIL ======================

  Widget _action(
      IconData icone, String label, Color couleur, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, color: couleur, size: 25),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: couleur,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _ouvrirFiche(Proverbe p) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          return Material(
            color: _creme,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: FondAfricainPainter()),
                ),
                SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        height: 14,
                        width: double.infinity,
                        child: CustomPaint(painter: FrisePainter()),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 26, 28, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _losange(),
                                const SizedBox(width: 8),
                                Text(
                                  p.langue,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _gris,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              p.texte,
                              style: const TextStyle(
                                fontSize: 25,
                                height: 1.35,
                                fontWeight: FontWeight.w700,
                                color: _marron,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Container(
                              height: 1,
                              color: _marron.withValues(alpha: 0.12),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'SIGNIFICATION',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                                color: Palette.terre,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              p.signification,
                              style: const TextStyle(
                                fontSize: 17.5,
                                height: 1.5,
                                color: Color(0xFF5C4A42),
                              ),
                            ),
                            const SizedBox(height: 26),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _action(
                                  p.favori == 1
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  'Favori',
                                  p.favori == 1 ? Palette.terre : _marron,
                                  () async {
                                    HapticFeedback.lightImpact();
                                    await _db.basculerFavori(p.idProverbe!);
                                    if (!ctx.mounted) return;
                                    setSheet(() =>
                                        p.favori = p.favori == 1 ? 0 : 1);
                                    if (mounted) setState(() {});
                                  },
                                ),
                                _action(Icons.edit_outlined, 'Modifier',
                                    _marron, () {
                                  Navigator.pop(ctx);
                                  _modifier(p);
                                }),
                                _action(Icons.share_outlined, 'Partager',
                                    _marron, () => _partager(p)),
                                _action(Icons.delete_outline_rounded,
                                    'Supprimer', Palette.terre, () {
                                  Navigator.pop(ctx);
                                  _supprimer(p);
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}