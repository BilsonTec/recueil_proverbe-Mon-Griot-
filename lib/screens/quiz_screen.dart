import 'dart:math' show min, pi, sin;
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/database_helper.dart';
import '../models/proverbe.dart';
import '../models/question_quiz.dart';
import '../services/quiz_service.dart';
import '../services/score_service.dart';
import '../widgets/motifs_africains.dart';

enum _Phase { intro, question, resultat }

class QuizScreen extends StatefulWidget {
  /// Optionnel : permet le bouton « Voir les proverbes » (0 accueil,
  /// 1 proverbes, 2 favoris, 3 quiz)
  final void Function(int)? onAllerVers;
  const QuizScreen({super.key, this.onAllerVers});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  static const _marron = Palette.marron;
  static const _creme = Palette.creme;
  static const _gris = Palette.gris;
  static const _dureeQuestion = 20; // secondes par question

  final _db = DatabaseHelper.instance;
  _Phase _phase = _Phase.intro;
  int _meilleurScore = 0; // sauvegardé durablement (ScoreService)
  int _nbProverbes = 0;
  bool _charge = false;
  List<QuestionQuiz> _questions = [];
  final List<bool?> _resultats = [];
  final List<Proverbe> _ratees = [];
  int _index = 0;
  int _score = 0;
  int _serie = 0;
  int _meilleureSerie = 0;
  String? _choisi; // null = pas encore répondu ; '' = temps écoulé
  bool _tempsEcoule = false;
  bool _nouveauRecord = false;
  bool _sonActif = true;

  late final AnimationController _chrono;
  late final AnimationController _secousse;
  late final AnimationController _pulse;
  late final ConfettiController _confettis;

  final _sonJuste = AudioPlayer();
  final _sonFaux = AudioPlayer();
  final _sonClic = AudioPlayer();
  final _sonVictoire = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _chrono = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _dureeQuestion),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) _tempsEcouleAtteint();
      });
    _secousse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _confettis = ConfettiController(duration: const Duration(seconds: 3));

    _chargerInfos();

    _sonJuste.setPlayerMode(PlayerMode.lowLatency);
    _sonFaux.setPlayerMode(PlayerMode.lowLatency);
    _sonClic.setPlayerMode(PlayerMode.lowLatency);
  }

  @override
  void dispose() {
    _chrono.dispose();
    _secousse.dispose();
    _pulse.dispose();
    _confettis.dispose();
    _sonJuste.dispose();
    _sonFaux.dispose();
    _sonClic.dispose();
    _sonVictoire.dispose();
    super.dispose();
  }

  // ====================== LOGIQUE ======================

  /// Nombre de proverbes (pour savoir si on peut jouer) et meilleur score
  Future<void> _chargerInfos() async {
    final nb = await _db.compter();
    final meilleur = await ScoreService.meilleurScore();
    if (!mounted) return;
    setState(() {
      _nbProverbes = nb;
      _meilleurScore = meilleur;
      _charge = true;
    });
  }

  Future<void> _jouer(AudioPlayer lecteur, String fichier) async {
    if (!_sonActif) return;
    try {
      await lecteur.stop();
      await lecteur.play(AssetSource(fichier));
    } catch (_) {
      // un souci de son ne doit jamais bloquer le jeu
    }
  }

  Future<void> _demarrer() async {
    final proverbes = await _db.listerProverbes();
    final questions = QuizService.genererQuestions(proverbes);
    if (questions.isEmpty || !mounted) return;
    HapticFeedback.mediumImpact();
    _jouer(_sonClic, 'son_clic.wav');
    _pulse.stop();
    setState(() {
      _questions = questions;
      _resultats
        ..clear()
        ..addAll(List<bool?>.filled(questions.length, null));
      _ratees.clear();
      _index = 0;
      _score = 0;
      _serie = 0;
      _meilleureSerie = 0;
      _choisi = null;
      _tempsEcoule = false;
      _nouveauRecord = false;
      _phase = _Phase.question;
    });
    _chrono.forward(from: 0);
  }

  void _repondre(String mot) {
    if (_choisi != null) return;
    _chrono.stop();
    final q = _questions[_index];
    final juste = q.verifier(mot);
    setState(() {
      _choisi = mot;
      _resultats[_index] = juste;
      if (juste) {
        _score++;
        _serie++;
        if (_serie > _meilleureSerie) _meilleureSerie = _serie;
      } else {
        _serie = 0;
        _ratees.add(q.proverbe);
      }
    });
    if (juste) {
      HapticFeedback.lightImpact();
      _jouer(_sonJuste, 'son_juste.wav');
    } else {
      HapticFeedback.heavyImpact();
      _jouer(_sonFaux, 'son_faux.wav');
      _secousse.forward(from: 0);
    }
  }

  void _tempsEcouleAtteint() {
    if (_choisi != null || !mounted) return;
    final q = _questions[_index];
    setState(() {
      _tempsEcoule = true;
      _choisi = '';
      _resultats[_index] = false;
      _serie = 0;
      _ratees.add(q.proverbe);
    });
    HapticFeedback.heavyImpact();
    _jouer(_sonFaux, 'son_faux.wav');
    _secousse.forward(from: 0);
  }

  void _suivant() {
    HapticFeedback.selectionClick();
    _jouer(_sonClic, 'son_clic.wav');
    if (_index < _questions.length - 1) {
      setState(() {
        _index++;
        _choisi = null;
        _tempsEcoule = false;
      });
      _chrono.forward(from: 0);
    } else {
      _terminer();
    }
  }

  void _terminer() {
    _chrono.stop();
    final gagne = _score / _questions.length >= 0.6;
    final record = _score > _meilleurScore;
    if (record) {
      _meilleurScore = _score;
      ScoreService.enregistrerMeilleurScore(_score);
    }
    setState(() {
      _nouveauRecord = record;
      _phase = _Phase.resultat;
    });
    if (gagne) {
      HapticFeedback.mediumImpact();
      _jouer(_sonVictoire, 'son_victoire.wav');
      _confettis.play();
      // Score parfait : une deuxième vague de confettis
      if (_score == _questions.length) {
        Future.delayed(const Duration(milliseconds: 3200), () {
          if (mounted && _phase == _Phase.resultat) _confettis.play();
        });
      }
    } else {
      _jouer(_sonClic, 'son_clic.wav');
    }
  }

  void _quitter() {
    _chrono.stop();
    _confettis.stop();
    setState(() => _phase = _Phase.intro);
    _pulse.repeat(reverse: true);
    _chargerInfos();
  }

  // ====================== BUILD ======================

  @override
  Widget build(BuildContext context) {
    final Widget contenu = switch (_phase) {
      _Phase.intro => _intro(),
      _Phase.question => _question(),
      _Phase.resultat => _resultat(),
    };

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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: KeyedSubtree(key: ValueKey(_phase), child: contenu),
            ),
          ),
          // Confettis par-dessus tout
          Align(
            alignment: const Alignment(0, -0.35),
            child: IgnorePointer(
              child: ConfettiWidget(
                confettiController: _confettis,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.05,
                numberOfParticles: 26,
                maxBlastForce: 24,
                minBlastForce: 9,
                gravity: 0.22,
                colors: const [
                  Palette.terre,
                  Palette.ocre,
                  Palette.vert,
                  Palette.soleil,
                  Palette.indigo,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Petit losange ocre (puce du motif)
  Widget _losange() => Transform.rotate(
        angle: pi / 4,
        child: Container(width: 7, height: 7, color: Palette.ocre),
      );

  // ====================== ÉCRAN D'ACCUEIL DU QUIZ ======================

  Widget _intro() {
    if (!_charge) {
      return const Center(
        child: CircularProgressIndicator(color: Palette.terre, strokeWidth: 3),
      );
    }
    final nb = _nbProverbes;
    final assez = nb >= QuizService.minProverbes;
    final nbQuestions = min(QuizService.maxQuestions, nb);

    Widget regle(String texte) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              _losange(),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  texte,
                  style: const TextStyle(
                      fontSize: 16, height: 1.3, color: _marron),
                ),
              ),
            ],
          ),
        );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quiz',
            style: TextStyle(
              fontFamily: 'ArchivoBlack',
              fontSize: 32,
              color: _marron,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Complétez le proverbe',
            style: TextStyle(fontSize: 13.5, color: _gris),
          ),
          const SizedBox(height: 40),

          // Exemple : le trou qui clignote doucement
          Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 30,
                height: 1.4,
                fontWeight: FontWeight.w700,
                color: _marron,
              ),
              children: [
                const TextSpan(text: "L'union fait la "),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, __) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Palette.terre
                                .withValues(alpha: 0.35 + 0.65 * _pulse.value),
                            width: 3,
                          ),
                        ),
                      ),
                      child: const Text(
                        '\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0',
                        style: TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Trouvez le mot qui manque.',
            style: TextStyle(fontSize: 14.5, color: _gris),
          ),
          const SizedBox(height: 36),

          regle('$nbQuestions questions, tirées au hasard'),
          regle('3 choix et $_dureeQuestion secondes pour répondre'),
          regle('Enchaînez les bonnes réponses pour lancer une série'),

          if (_meilleurScore > 0) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.emoji_events_rounded,
                    color: Palette.ocre, size: 24),
                const SizedBox(width: 10),
                Text(
                  'Meilleur score : $_meilleurScore',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: _marron,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 32),

          if (assez)
            FilledButton.icon(
              onPressed: _demarrer,
              icon: const Icon(Icons.play_arrow_rounded, size: 26),
              label: const Text('Commencer'),
              style: FilledButton.styleFrom(
                backgroundColor: _marron,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(58),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else ...[
            Text(
              'Il faut au moins ${QuizService.minProverbes} proverbes pour jouer. '
              'Vous en avez $nb.',
              style: const TextStyle(
                  fontSize: 15, height: 1.4, color: Palette.terre),
            ),
            if (widget.onAllerVers != null)
              TextButton.icon(
                onPressed: () => widget.onAllerVers!.call(1),
                icon: const Icon(Icons.arrow_forward_rounded, size: 19),
                label: const Text('Ajouter des proverbes'),
                style: TextButton.styleFrom(
                  foregroundColor: Palette.terre,
                  padding: EdgeInsets.zero,
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ====================== QUESTION ======================

  Widget _question() {
    final q = _questions[_index];
    final repondu = _choisi != null;
    final juste = repondu && q.verifier(_choisi!);
    final derniere = _index == _questions.length - 1;

    return Column(
      children: [
        _barreHaut(),
        _tirets(),
        _chronoEtScore(),
        Expanded(
          // Secousse quand la réponse est fausse
          child: AnimatedBuilder(
            animation: _secousse,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                sin(_secousse.value * pi * 6) * 9 * (1 - _secousse.value),
                0,
              ),
              child: child,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'COMPLÉTEZ LE PROVERBE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: Palette.terre,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _phrase(q, repondu, juste),
                  const SizedBox(height: 26),
                  Divider(
                      height: 1, color: _marron.withValues(alpha: 0.10)),
                  for (int i = 0; i < q.choix.length; i++) ...[
                    _option(q, i),
                    Divider(
                        height: 1, color: _marron.withValues(alpha: 0.10)),
                  ],
                  if (repondu) ...[
                    const SizedBox(height: 22),
                    _retour(q, juste),
                  ],
                ],
              ),
            ),
          ),
        ),
        // Bouton Suivant (apparaît après la réponse)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
          child: SizedBox(
            height: 56,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: repondu
                  ? FilledButton.icon(
                      key: const ValueKey('suivant'),
                      onPressed: _suivant,
                      icon: Icon(
                        derniere
                            ? Icons.emoji_events_rounded
                            : Icons.arrow_forward_rounded,
                        size: 22,
                      ),
                      label: Text(derniere ? 'Voir mon score' : 'Suivant'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _marron,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(56),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('vide')),
            ),
          ),
        ),
      ],
    );
  }

  Widget _barreHaut() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: _quitter,
            icon: const Icon(Icons.close_rounded, color: _marron),
          ),
          Expanded(
            child: Text(
              'Question ${_index + 1} / ${_questions.length}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _marron,
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _sonActif = !_sonActif),
            icon: Icon(
              _sonActif ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              color: _marron,
            ),
          ),
        ],
      ),
    );
  }

  /// Une barre par question : verte (juste), terre cuite (faux), grise (à venir)
  Widget _tirets() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
      child: Row(
        children: List.generate(_questions.length, (i) {
          final r = _resultats[i];
          final couleur = r == true
              ? Palette.vert
              : r == false
                  ? Palette.terre
                  : i == _index
                      ? _marron.withValues(alpha: 0.35)
                      : _marron.withValues(alpha: 0.12);
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: couleur,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _chronoEtScore() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _chrono,
            builder: (context, _) {
              final reste = 1 - _chrono.value;
              final secondes = (reste * _dureeQuestion).ceil();
              final urgent = reste < 0.25 && _choisi == null;
              final couleur = urgent ? Palette.terre : Palette.ocre;
              return Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: reste,
                        minHeight: 6,
                        backgroundColor: _marron.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation(couleur),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 34,
                    child: Text(
                      '${secondes}s',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: couleur,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Score  $_score',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _marron,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: _serie >= 2
                    ? Row(
                        key: ValueKey(_serie),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              color: Palette.ocre, size: 22),
                          const SizedBox(width: 2),
                          Text(
                            'Série ×$_serie',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Palette.ocre,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox(key: ValueKey(0), height: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// La phrase avec son trou, qui se remplit quand on répond
  Widget _phrase(QuestionQuiz q, bool repondu, bool juste) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 27,
          height: 1.4,
          fontWeight: FontWeight.w700,
          color: _marron,
        ),
        children: [
          TextSpan(text: q.avant),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              constraints: const BoxConstraints(minWidth: 76),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: !repondu
                        ? Palette.terre
                        : (juste ? Palette.vert : Palette.terre),
                    width: 3,
                  ),
                ),
              ),
              child: Text(
                repondu ? q.motCache : '\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0\u00A0',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: juste ? Palette.vert : Palette.terre,
                ),
              ),
            ),
          ),
          TextSpan(text: q.apres),
        ],
      ),
    );
  }

  Widget _option(QuestionQuiz q, int i) {
    final mot = q.choix[i];
    final repondu = _choisi != null;
    final estBonne = q.verifier(mot);
    final estChoisi = repondu && mot == _choisi;

    Color fond = Colors.transparent;
    Color texte = _marron;
    IconData? icone;
    if (repondu) {
      if (estBonne) {
        fond = Palette.vert.withValues(alpha: 0.12);
        texte = Palette.vert;
        icone = Icons.check_circle_rounded;
      } else if (estChoisi) {
        fond = Palette.terre.withValues(alpha: 0.12);
        texte = Palette.terre;
        icone = Icons.cancel_rounded;
      } else {
        texte = _marron.withValues(alpha: 0.35);
      }
    }

    return AnimatedScale(
      scale: (repondu && estBonne && estChoisi) ? 1.03 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: InkWell(
        onTap: repondu ? null : () => _repondre(mot),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          color: fond,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
          child: Row(
            children: [
              Text(
                String.fromCharCode(65 + i),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: repondu ? texte : Palette.ocre,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  mot,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: texte,
                  ),
                ),
              ),
              if (icone != null) Icon(icone, color: texte, size: 26),
            ],
          ),
        ),
      ),
    );
  }

  /// Retour après la réponse : bravo ou raté, et le sens du proverbe
  Widget _retour(QuestionQuiz q, bool juste) {
    const bravos = ['Bravo !', 'Exact !', 'Bien joué !', 'Parfait !'];
    final titre = juste
        ? bravos[_index % bravos.length]
        : (_tempsEcoule ? 'Temps écoulé !' : 'Raté !');
    final couleur = juste ? Palette.vert : Palette.terre;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOut,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                juste ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: couleur,
                size: 26,
              ),
              const SizedBox(width: 8),
              Text(
                titre,
                style: TextStyle(
                  fontFamily: 'ArchivoBlack',
                  fontSize: 20,
                  color: couleur,
                ),
              ),
            ],
          ),
          if (!juste)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'C\'était « ${q.motCache} »',
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _marron,
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'Sens : ${q.proverbe.signification}',
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              color: Color(0xFF5C4A42),
            ),
          ),
        ],
      ),
    );
  }

  // ====================== RÉSULTAT ======================

  Widget _stat(String valeur, String libelle) {
    return Column(
      children: [
        Text(
          valeur,
          style: const TextStyle(
            fontFamily: 'ArchivoBlack',
            fontSize: 24,
            color: _marron,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          libelle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, height: 1.3, color: _gris),
        ),
      ],
    );
  }

  Widget _separateurVertical() => Container(
        width: 1,
        height: 38,
        color: _marron.withValues(alpha: 0.15),
      );

  Widget _resultat() {
    final n = _questions.length;
    final ratio = n == 0 ? 0.0 : _score / n;
    final message = ratio >= 0.9
        ? 'Griot confirmé !'
        : ratio >= 0.7
            ? 'Beau parcours !'
            : ratio >= 0.5
                ? 'Pas mal, continuez !'
                : 'Courage, on recommence !';
    final precision = (ratio * 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 34, 24, 40),
      child: Column(
        children: [
          const Text(
            'VOTRE SCORE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: Palette.terre,
            ),
          ),
          const SizedBox(height: 6),
          // Le score défile de 0 jusqu'à sa valeur
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: _score),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$v',
                  style: const TextStyle(
                    fontFamily: 'ArchivoBlack',
                    fontSize: 100,
                    height: 1.05,
                    color: Palette.terre,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    ' / $n',
                    style: const TextStyle(
                      fontFamily: 'ArchivoBlack',
                      fontSize: 28,
                      color: _gris,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'ArchivoBlack',
              fontSize: 22,
              color: _marron,
            ),
          ),
          if (_nouveauRecord) ...[
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (context, v, child) =>
                  Transform.scale(scale: v, child: child),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emoji_events_rounded,
                      color: Palette.ocre, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Nouveau record !',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Palette.ocre,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: _stat('$_score', 'Bonnes\nréponses')),
              _separateurVertical(),
              Expanded(child: _stat('×$_meilleureSerie', 'Meilleure\nsérie')),
              _separateurVertical(),
              Expanded(child: _stat('$precision%', 'Précision')),
            ],
          ),

          if (_ratees.isNotEmpty) ...[
            const SizedBox(height: 34),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'À réviser',
                style: const TextStyle(
                  fontFamily: 'ArchivoBlack',
                  fontSize: 17,
                  color: _marron,
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (final p in _ratees.take(4))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: _losange(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        p.texte,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15.5,
                          height: 1.35,
                          color: _marron,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_ratees.length > 4)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4, left: 19),
                  child: Text(
                    '+ ${_ratees.length - 4} autres',
                    style: const TextStyle(fontSize: 13.5, color: _gris),
                  ),
                ),
              ),
          ],

          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _demarrer,
            icon: const Icon(Icons.replay_rounded, size: 22),
            label: const Text('Rejouer'),
            style: FilledButton.styleFrom(
              backgroundColor: _marron,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(56),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _quitter,
            style: TextButton.styleFrom(foregroundColor: _gris),
            child: const Text('Retour', style: TextStyle(fontSize: 15)),
          ),
        ],
      ),
    );
  }
}