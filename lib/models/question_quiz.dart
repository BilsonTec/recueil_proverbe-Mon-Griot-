import 'proverbe.dart';

/// Une question du quiz « Complète le proverbe ».
/// Le texte est coupé en deux : [avant] + (mot caché) + [apres].
class QuestionQuiz {
  final Proverbe proverbe;
  final String avant;
  final String apres;
  final String motCache;
  final List<String> choix;

  const QuestionQuiz({
    required this.proverbe,
    required this.avant,
    required this.apres,
    required this.motCache,
    required this.choix,
  });

  /// Le proverbe avec un trou à la place du mot caché
  String get texteTrou => '${avant}______$apres';

  /// Vérifie la réponse de l'utilisateur
  bool verifier(String reponse) => reponse == motCache;
}