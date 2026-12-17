import '../models/proverbe.dart';

// TEMPORAIRE : toute cette liste sera remplacée par DatabaseHelper
// (listerProverbes, insererProverbe, modifierProverbe, supprimerProverbe...)
final List<Proverbe> proverbesTemp = [
  Proverbe(
    texte:
        'Si tu veux aller vite, marche seul ; si tu veux aller loin, marchons ensemble.',
    langue: 'Africain',
    signification:
        "Seul, on avance vite ; ensemble, on va plus loin. Les grandes réalisations demandent de l'entraide.",
  ),
  Proverbe(
    texte:
        "Tant que le lion n'aura pas son propre historien, l'histoire de la chasse glorifiera toujours le chasseur.",
    langue: 'Africain',
    signification:
        "Celui qui ne raconte pas sa propre histoire laisse les autres la raconter à leur avantage.",
  ),
  Proverbe(
    texte: "C'est en forgeant qu'on devient forgeron.",
    langue: 'Français',
    signification:
        "C'est en pratiquant régulièrement qu'on progresse et qu'on devient bon.",
  ),
  Proverbe(
    texte: "Petit à petit, l'oiseau fait son nid.",
    langue: 'Français',
    signification:
        "Avec de la patience et de la persévérance, on finit par réussir.",
  ),
  Proverbe(
    texte: "L'union fait la force.",
    langue: 'Français',
    signification: "Ensemble, on est plus fort que seul.",
  ),
  Proverbe(
    texte: 'Après la pluie, le beau temps.',
    langue: 'Français',
    signification: 'Les moments difficiles finissent toujours par passer.',
  ),
  Proverbe(
    texte: "Rome ne s'est pas faite en un jour.",
    langue: 'Français',
    signification: 'Les grandes choses demandent du temps.',
  ),
];

/// Vérifie si un texte existe déjà (sans tenir compte de la casse ni des
/// espaces autour). [exclure] = le proverbe en cours de modification.
/// Même rôle que DatabaseHelper.existeTexte(texte, idAExclure) de l'UML.
bool existeTexte(String texte, {Proverbe? exclure}) {
  final t = texte.trim().toLowerCase();
  return proverbesTemp.any(
    (p) => !identical(p, exclure) && p.texte.trim().toLowerCase() == t,
  );
}