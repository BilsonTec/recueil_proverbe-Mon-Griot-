import 'package:flutter_test/flutter_test.dart';
import 'package:proverbes_app/models/proverbe.dart';
import 'package:proverbes_app/services/quiz_service.dart';

void main() {
  group('QuizService', () {
    final proverbes = [
      const Proverbe(texte: 'Proverbe A', categorie: 'Patience'),
      const Proverbe(texte: 'Proverbe B', categorie: 'Courage'),
      const Proverbe(texte: 'Proverbe C', categorie: 'Sagesse'),
    ];

    test('crée des questions avec la bonne catégorie parmi les choix', () {
      final questions = QuizService().creerQuestions(proverbes);

      expect(questions, hasLength(3));
      for (final question in questions) {
        expect(question.choices, contains(question.answer));
        expect(question.choices.toSet(), hasLength(question.choices.length));
        expect(question.choices.length, 3);
      }
    });

    test('limite le nombre de questions demandé', () {
      final questions = QuizService().creerQuestions(proverbes, limite: 2);

      expect(questions, hasLength(2));
    });

    test('ne propose pas de quiz avec une seule catégorie', () {
      final questions = QuizService().creerQuestions([
        const Proverbe(texte: 'A', categorie: 'Sagesse'),
        const Proverbe(texte: 'B', categorie: 'Sagesse'),
      ]);

      expect(questions, isEmpty);
    });
  });
}
