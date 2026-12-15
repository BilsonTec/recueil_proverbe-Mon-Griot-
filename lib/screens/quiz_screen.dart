import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/proverbe.dart';
import '../services/quiz_service.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final _database = DatabaseHelper.instance;
  final _quizService = QuizService();
  late Future<List<Proverbe>> _proverbes;
  List<QuizQuestion> _questions = [];
  int _index = 0;
  int _score = 0;
  String? _selection;
  bool _termine = false;

  @override
  void initState() {
    super.initState();
    _proverbes = _database.obtenirTous();
    _preparer();
  }

  Future<void> _preparer() async {
    final proverbes = await _proverbes;
    if (!mounted) return;
    setState(() => _questions = _quizService.creerQuestions(proverbes));
  }

  void _recommencer() {
    setState(() {
      _questions = _quizService.creerQuestions(
        _questions.map((q) => q.proverbe).toList(),
      );
      _index = 0;
      _score = 0;
      _selection = null;
      _termine = false;
    });
  }

  void _valider() {
    if (_selection == null) return;
    setState(() {
      if (_selection == _questions[_index].answer) _score++;
      if (_index == _questions.length - 1) {
        _termine = true;
      } else {
        _index++;
      }
      _selection = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz de sagesse')),
      body: FutureBuilder<List<Proverbe>>(
        future: _proverbes,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(child: Text('Impossible de charger le quiz.'));
          if (!snapshot.hasData ||
              _questions.isEmpty && snapshot.data!.length > 1) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_questions.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Text(
                  'Ajoutez des proverbes dans au moins deux catégories pour démarrer le quiz.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (_termine) return _resultat();

          final question = _questions[_index];
          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'QUESTION ${_index + 1} / ${_questions.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: Color(0xFF527064),
                    ),
                  ),
                  Text(
                    'Score : $_score',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (_index + 1) / _questions.length,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(height: 28),
              const Text(
                'À quelle catégorie appartient ce proverbe ?',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    '« ${question.proverbe.texte} »',
                    style: const TextStyle(
                      fontSize: 22,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ...question.choices.map((choix) {
                final choisi = _selection == choix;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: () => setState(() => _selection = choix),
                    style: OutlinedButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      backgroundColor: choisi
                          ? const Color(0xFFE7F1E9)
                          : Colors.white,
                      side: BorderSide(
                        color: choisi
                            ? const Color(0xFF245B4A)
                            : const Color(0xFFE1E5E1),
                        width: choisi ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      choix,
                      style: TextStyle(
                        color: choisi
                            ? const Color(0xFF245B4A)
                            : const Color(0xFF26342D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _selection == null ? null : _valider,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  _index == _questions.length - 1
                      ? 'Voir mon résultat'
                      : 'Valider et continuer',
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _resultat() {
    final pourcentage = _score / _questions.length;
    final message = pourcentage >= .8
        ? 'Belle sagesse !'
        : pourcentage >= .5
        ? 'Bien joué !'
        : 'Continuez à cultiver votre sagesse.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              pourcentage >= .8 ? Icons.workspace_premium : Icons.auto_awesome,
              size: 70,
              color: const Color(0xFF36765E),
            ),
            const SizedBox(height: 18),
            Text(
              message,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Vous avez obtenu $_score bonne${_score == 1 ? ' réponse' : 's'} sur ${_questions.length}.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _recommencer,
              icon: const Icon(Icons.replay),
              label: const Text('Rejouer'),
            ),
          ],
        ),
      ),
    );
  }
}
