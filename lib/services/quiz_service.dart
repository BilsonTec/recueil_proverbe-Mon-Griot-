import 'dart:math';

import '../models/proverbe.dart';

class QuizQuestion {
  const QuizQuestion({required this.proverbe, required this.choices});

  final Proverbe proverbe;
  final List<String> choices;
  String get answer => proverbe.categorie;
}

class QuizService {
  QuizService({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<QuizQuestion> creerQuestions(
    List<Proverbe> proverbes, {
    int limite = 10,
  }) {
    final categories = proverbes.map((p) => p.categorie).toSet().toList();
    if (categories.length < 2) return [];

    final questions = <QuizQuestion>[];
    for (final proverbe in proverbes) {
      final mauvaisesReponses =
          categories.where((c) => c != proverbe.categorie).toList()
            ..shuffle(_random);
      final choix = [proverbe.categorie, ...mauvaisesReponses.take(3)]
        ..shuffle(_random);
      questions.add(QuizQuestion(proverbe: proverbe, choices: choix));
    }
    questions.shuffle(_random);
    return questions.take(limite).toList();
  }
}
