import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/proverbe.dart';
import 'formulaire_screen.dart';

class ListeScreen extends StatefulWidget {
  const ListeScreen({super.key});

  @override
  State<ListeScreen> createState() => _ListeScreenState();
}

class _ListeScreenState extends State<ListeScreen> {
  final _database = DatabaseHelper.instance;
  final _recherche = TextEditingController();
  late Future<List<Proverbe>> _proverbes;
  String _filtre = '';

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    _recherche.dispose();
    super.dispose();
  }

  void _charger() => _proverbes = _database.obtenirTous();

  Future<void> _actualiser() async {
    setState(_charger);
  }

  Future<void> _ouvrirFormulaire([Proverbe? proverbe]) async {
    final modifie = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FormulaireScreen(proverbe: proverbe)),
    );
    if (modifie == true && mounted) await _actualiser();
  }

  Future<void> _supprimer(Proverbe proverbe) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer ce proverbe ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirme == true && proverbe.id != null) {
      await _database.supprimer(proverbe.id!);
      if (mounted) await _actualiser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes proverbes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _recherche,
              onChanged: (value) =>
                  setState(() => _filtre = value.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Rechercher un proverbe ou une catégorie',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _filtre.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _recherche.clear();
                          setState(() => _filtre = '');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Proverbe>>(
              future: _proverbes,
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return const Center(
                    child: Text('Erreur lors du chargement.'),
                  );
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final items = snapshot.data!
                    .where(
                      (p) =>
                          p.texte.toLowerCase().contains(_filtre) ||
                          p.auteur.toLowerCase().contains(_filtre) ||
                          p.categorie.toLowerCase().contains(_filtre),
                    )
                    .toList();
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      _filtre.isEmpty
                          ? 'Aucun proverbe pour le moment.'
                          : 'Aucun résultat.',
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _actualiser,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final proverbe = items[index];
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 12, 8, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      proverbe.texte,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        height: 1.35,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: proverbe.estFavori
                                        ? 'Retirer des favoris'
                                        : 'Ajouter aux favoris',
                                    onPressed: () async {
                                      await _database.basculerFavori(proverbe);
                                      if (mounted) await _actualiser();
                                    },
                                    icon: Icon(
                                      proverbe.estFavori
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: proverbe.estFavori
                                          ? const Color(0xFFD65B52)
                                          : Colors.grey,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (action) {
                                      if (action == 'modifier')
                                        _ouvrirFormulaire(proverbe);
                                      if (action == 'supprimer')
                                        _supprimer(proverbe);
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'modifier',
                                        child: Text('Modifier'),
                                      ),
                                      PopupMenuItem(
                                        value: 'supprimer',
                                        child: Text('Supprimer'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _CategorieChip(label: proverbe.categorie),
                                  const SizedBox(width: 8),
                                  Text(
                                    proverbe.auteur,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategorieChip extends StatelessWidget {
  const _CategorieChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFE7F1E9),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF245B4A),
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
