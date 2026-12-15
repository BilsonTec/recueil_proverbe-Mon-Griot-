import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/proverbe.dart';

class FavorisScreen extends StatefulWidget {
  const FavorisScreen({super.key});

  @override
  State<FavorisScreen> createState() => _FavorisScreenState();
}

class _FavorisScreenState extends State<FavorisScreen> {
  final _database = DatabaseHelper.instance;
  late Future<List<Proverbe>> _favoris;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() => _favoris = _database.obtenirFavoris();

  Future<void> _actualiser() async => setState(_charger);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: FutureBuilder<List<Proverbe>>(
        future: _favoris,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const Center(
              child: Text('Erreur lors du chargement des favoris.'),
            );
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final favoris = snapshot.data!;
          if (favoris.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 54,
                      color: Color(0xFF8A9B91),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Votre collection est encore vide',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Touchez le cœur d’un proverbe pour le retrouver ici.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _actualiser,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: favoris.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final proverbe = favoris[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    title: Text(
                      proverbe.texte,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${proverbe.auteur}  ·  ${proverbe.categorie}',
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: 'Retirer des favoris',
                      icon: const Icon(
                        Icons.favorite,
                        color: Color(0xFFD65B52),
                      ),
                      onPressed: () async {
                        await _database.basculerFavori(proverbe);
                        if (mounted) await _actualiser();
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
