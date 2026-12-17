import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/proverbes_temp.dart';
import '../models/proverbe.dart';
import '../widgets/motifs_africains.dart';

/// Ajout (proverbe == null) ou modification d'un proverbe.
/// Renvoie le Proverbe saisi via Navigator.pop.
class FormulaireScreen extends StatefulWidget {
  final Proverbe? proverbe;
  const FormulaireScreen({super.key, this.proverbe});

  @override
  State<FormulaireScreen> createState() => _FormulaireScreenState();
}

class _FormulaireScreenState extends State<FormulaireScreen> {
  static const _marron = Palette.marron;
  static const _creme = Palette.creme;
  static const _gris = Palette.gris;

  final _cle = GlobalKey<FormState>();
  late final TextEditingController _texte;
  late final TextEditingController _langue;
  late final TextEditingController _sens;

  bool get _edition => widget.proverbe != null;

  @override
  void initState() {
    super.initState();
    _texte = TextEditingController(text: widget.proverbe?.texte ?? '');
    _langue = TextEditingController(text: widget.proverbe?.langue ?? '');
    _sens = TextEditingController(text: widget.proverbe?.signification ?? '');
  }

  @override
  void dispose() {
    _texte.dispose();
    _langue.dispose();
    _sens.dispose();
    super.dispose();
  }

  /// Langues proposées en un tap : les classiques + celles déjà utilisées
  List<String> get _suggestions => <String>{
        'Baoulé',
        'Dioula',
        'Bété',
        'Sénoufo',
        'Français',
        ...proverbesTemp.map((p) => p.langue),
      }.toList();

  // ---------- UML : valider() et enregistrer() ----------

  bool valider() => _cle.currentState?.validate() ?? false;

  void enregistrer() {
    if (!valider()) {
      HapticFeedback.mediumImpact();
      return;
    }
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(Proverbe(
      idProverbe: widget.proverbe?.idProverbe,
      texte: _texte.text.trim(),
      langue: _langue.text.trim(),
      signification: _sens.text.trim(),
      favori: widget.proverbe?.favori ?? 0,
    ));
  }

  // ---------- Interface : champs à plat, simple ligne dessous ----------

  InputDecoration _deco(String label) {
    UnderlineInputBorder ligne(Color c, [double w = 1]) => UnderlineInputBorder(
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _gris, fontSize: 15.5),
      floatingLabelStyle: const TextStyle(
        color: Palette.terre,
        fontWeight: FontWeight.w700,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: ligne(_marron.withValues(alpha: 0.25)),
      enabledBorder: ligne(_marron.withValues(alpha: 0.25)),
      focusedBorder: ligne(Palette.terre, 1.8),
      errorBorder: ligne(Palette.terre),
      focusedErrorBorder: ligne(Palette.terre, 1.8),
      errorStyle: const TextStyle(color: Palette.terre),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langueSaisie = _langue.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: _creme,
      appBar: AppBar(
        backgroundColor: _creme,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: _marron,
        centerTitle: false,
        title: Text(
          _edition ? 'Modifier le proverbe' : 'Nouveau proverbe',
          style: const TextStyle(
            fontFamily: 'ArchivoBlack',
            fontSize: 18,
            color: _marron,
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(10),
          child: SizedBox(
            height: 10,
            width: double.infinity,
            child: CustomPaint(painter: FrisePainter()),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Motif africain en fond de page
          const Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(painter: FondAfricainPainter()),
            ),
          ),
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Form(
                    key: _cle,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Proverbe ---
                        TextFormField(
                          controller: _texte,
                          minLines: 2,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          keyboardType: TextInputType.multiline,
                          style: const TextStyle(
                              fontSize: 18, height: 1.35, color: _marron),
                          decoration: _deco('Le proverbe'),
                          validator: (v) {
                            final t = (v ?? '').trim();
                            if (t.isEmpty) return 'Saisissez le proverbe';
                            if (existeTexte(t, exclure: widget.proverbe)) {
                              return 'Ce proverbe existe déjà';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 26),

                        // --- Langue ---
                        TextFormField(
                          controller: _langue,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                              fontSize: 18, color: _marron),
                          decoration: _deco('Langue d\'origine'),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Indiquez la langue'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        // Suggestions : simples mots, sans boîtes
                        Wrap(
                          spacing: 20,
                          runSpacing: 4,
                          children: _suggestions.map((s) {
                            final actif = langueSaisie == s.toLowerCase();
                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _langue.text = s);
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Text(
                                  s,
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: actif
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: actif ? Palette.terre : _gris,
                                    decoration: actif
                                        ? TextDecoration.underline
                                        : TextDecoration.none,
                                    decorationColor: Palette.terre,
                                    decorationThickness: 2,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 22),

                        // --- Signification ---
                        TextFormField(
                          controller: _sens,
                          minLines: 3,
                          maxLines: 6,
                          textCapitalization: TextCapitalization.sentences,
                          keyboardType: TextInputType.multiline,
                          style: const TextStyle(
                              fontSize: 17, height: 1.4, color: _marron),
                          decoration: _deco('Signification'),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Expliquez le sens du proverbe'
                              : null,
                        ),
                        const SizedBox(height: 36),

                        // --- Enregistrer ---
                        FilledButton.icon(
                          onPressed: enregistrer,
                          icon: Icon(
                            _edition ? Icons.check_rounded : Icons.add_rounded,
                            size: 22,
                          ),
                          label: Text(_edition
                              ? 'Enregistrer'
                              : 'Ajouter le proverbe'),
                          style: FilledButton.styleFrom(
                            backgroundColor: _marron,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(54),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}