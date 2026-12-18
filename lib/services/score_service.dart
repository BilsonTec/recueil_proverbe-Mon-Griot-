import 'package:shared_preferences/shared_preferences.dart';

/// Garde le meilleur score du quiz, même après la fermeture de l'application.
class ScoreService {
  static const _cle = 'meilleur_score_quiz';

  static Future<int> meilleurScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_cle) ?? 0;
  }

  static Future<void> enregistrerMeilleurScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cle, score);
  }
}