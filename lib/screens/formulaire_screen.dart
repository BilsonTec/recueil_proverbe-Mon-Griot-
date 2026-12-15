import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/proverbe.dart';

class FormulaireScreen extends StatefulWidget {
  const FormulaireScreen({super.key, this.proverbe});

  final Proverbe? proverbe;

  @override
  State<FormulaireScreen> createState() => _FormulaireScreenState();
}

class _FormulaireScreenState extends State<FormulaireScreen> {
  final _formKey = GlobalKey<FormState>();
  final _texte = TextEditingController();
  final _auteur = TextEditingController();
  final _categorie = TextEditingController();
  final _database = DatabaseHelper.instance;
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    final proverbe = widget.proverbe;
    if (proverbe != null) {
      _texte.text = proverbe.texte;
      _auteur.text = proverbe.auteur;
      _categorie.text = proverbe.categorie;
    }
  }

  @override
  void dispose() {
    _texte.dispose();
    _auteur.dispose();
    _categorie.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _enregistrement = true);
    final ancien = widget.proverbe;
    final proverbe = Proverbe(
      id: ancien?.id,
      texte: _texte.text.trim(),
      auteur: _auteur.text.trim().isEmpty ? 'Anonyme' : _auteur.text.trim(),
      categorie: _categorie.text.trim(),
      estFavori: ancien?.estFavori ?? false,
    );
    try {
      if (ancien == null) {
        await _database.ajouter(proverbe);
      } else {
        await _database.modifier(proverbe);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _enregistrement = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enregistrement impossible. Réessayez.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modification = widget.proverbe != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(modification ? 'Modifier le proverbe' : 'Nouveau proverbe'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Gardez près de vous les mots qui comptent.',
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _texte,
              maxLines: 5,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(
                'Le proverbe',
                Icons.format_quote_rounded,
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Saisissez le proverbe.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _auteur,
              textCapitalization: TextCapitalization.words,
              decoration: _decoration(
                'Auteur (facultatif)',
                Icons.person_outline,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _categorie,
              textCapitalization: TextCapitalization.words,
              decoration: _decoration('Catégorie', Icons.sell_outlined),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Saisissez une catégorie.'
                  : null,
            ),
            const SizedBox(height: 26),
            FilledButton.icon(
              onPressed: _enregistrement ? null : _enregistrer,
              icon: _enregistrement
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(
                modification
                    ? 'Enregistrer les changements'
                    : 'Ajouter à ma collection',
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    alignLabelWithHint: true,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
  );
}
