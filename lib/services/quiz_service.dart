import 'dart:math';
import '../models/proverbe.dart';
import '../models/question_quiz.dart';

/// Génère les questions du quiz à partir des proverbes.
/// Ce code est dans un service (et non dans l'écran) : l'écran se contente
/// d'afficher, comme prévu dans le diagramme de classes.
class QuizService {
  static const int minProverbes = 4; // RG4 : assez de proverbes pour les faux choix
  static const int maxQuestions = 10; // RG5 : 10 questions au maximum
  static const int longueurMin = 4; // RG6 : mot caché de 4 lettres ou plus

  // Découpe un « mot » de la phrase :
  //  1 = signes avant, 2 = début jusqu'à l'apostrophe (l', n'...),
  //  3 = le mot lui-même, 4 = signes après (. , ; ...)
  static final RegExp _decoupe = RegExp(
    r"^([^\p{L}]*)(.*?['’])?(\p{L}[\p{L}\-]*)([^\p{L}]*)$",
    unicode: true,
  );

  static List<QuestionQuiz> genererQuestions(
    List<Proverbe> proverbes, {
    int max = maxQuestions,
  }) {
    if (proverbes.length < minProverbes) return [];
    final hasard = Random();

    // Réservoir de mots pour fabriquer les faux choix
    final reservoir = <_MotSource>[];
    for (final p in proverbes) {
      for (final token in p.texte.split(' ')) {
        final m = _decoupe.firstMatch(token);
        final mot = m?.group(3);
        if (mot != null && mot.runes.length >= longueurMin) {
          reservoir.add(_MotSource(p, mot));
        }
      }
    }

    final melanges = [...proverbes]..shuffle(hasard);
    final questions = <QuestionQuiz>[];
    for (final p in melanges) {
      if (questions.length >= max) break;
      final q = _creerQuestion(p, reservoir, hasard);
      if (q != null) questions.add(q);
    }
    return questions;
  }

  static QuestionQuiz? _creerQuestion(
    Proverbe p,
    List<_MotSource> reservoir,
    Random hasard,
  ) {
    final tokens = p.texte.split(' ');

    // Mots qu'on peut cacher (4 lettres ou plus)
    final candidats = <int>[];
    final decoupes = <int, RegExpMatch>{};
    for (int i = 0; i < tokens.length; i++) {
      final m = _decoupe.firstMatch(tokens[i]);
      if (m == null) continue;
      if (m.group(3)!.runes.length >= longueurMin) {
        candidats.add(i);
        decoupes[i] = m;
      }
    }
    if (candidats.isEmpty) return null; // proverbe sans mot assez long : on saute

    // On évite de cacher le premier mot (sa majuscule donnerait la réponse)
    final prefere = candidats.where((i) => i > 0).toList();
    final choisis = prefere.isNotEmpty ? prefere : candidats;
    final i = choisis[hasard.nextInt(choisis.length)];
    final m = decoupes[i]!;
    final mot = m.group(3)!;

    final avantMot = '${m.group(1) ?? ''}${m.group(2) ?? ''}';
    final apresMot = m.group(4) ?? '';
    final avant = (i > 0 ? '${tokens.sublist(0, i).join(' ')} ' : '') + avantMot;
    final apres =
        apresMot + (i < tokens.length - 1 ? ' ${tokens.sublist(i + 1).join(' ')}' : '');

    // 2 faux choix pris dans d'autres proverbes, de longueur proche
    final longueur = mot.runes.length;
    final autres = reservoir
        .where((r) =>
            !identical(r.proverbe, p) &&
            r.mot.toLowerCase() != mot.toLowerCase())
        .map((r) => r.mot.toLowerCase())
        .toSet()
        .toList();
    if (autres.length < 2) return null;

    autres.shuffle(hasard);
    autres.sort((a, b) => (a.runes.length - longueur)
        .abs()
        .compareTo((b.runes.length - longueur).abs()));
    final proches = autres.take(6).toList()..shuffle(hasard);

    final majuscule = mot[0] != mot[0].toLowerCase();
    final faux = proches.take(2).map((w) => _adapter(w, majuscule)).toList();

    final choix = [mot, ...faux]..shuffle(hasard);
    return QuestionQuiz(
      proverbe: p,
      avant: avant,
      apres: apres,
      motCache: mot,
      choix: choix,
    );
  }

  /// Même majuscule que le mot caché, pour ne pas trahir la bonne réponse
  static String _adapter(String mot, bool majuscule) =>
      majuscule ? mot[0].toUpperCase() + mot.substring(1) : mot;
}

class _MotSource {
  final Proverbe proverbe;
  final String mot;
  const _MotSource(this.proverbe, this.mot);
}