import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/proverbe.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenQuiz,
  });

  final ValueChanged<int> onNavigate;
  final VoidCallback onOpenQuiz;

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  final _database = DatabaseHelper.instance;
  late Future<List<Proverbe>> _proverbes;

  @override
  void initState() {
    super.initState();
    _proverbes = _database.obtenirTous();
  }

  Future<void> _actualiser() async {
    setState(() => _proverbes = _database.obtenirTous());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Le carnet de sagesse'),
        actions: [
          IconButton(
            tooltip: 'Lancer le quiz',
            onPressed: widget.onOpenQuiz,
            icon: const Icon(Icons.psychology_alt_outlined),
          ),
        ],
      ),
      body: FutureBuilder<List<Proverbe>>(
        future: _proverbes,
        builder: (context, snapshot) {
          if (snapshot.hasError) return _ErreurChargement(onRetry: _actualiser);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final proverbes = snapshot.data!;
          final proverbeDuJour = proverbes.isEmpty ? null : proverbes.first;
          return RefreshIndicator(
            onRefresh: _actualiser,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                Text(
                  'Une pensée pour\ncommencer la journée.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: const Color(0xFF20352D),
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 22),
                if (proverbeDuJour != null)
                  _CitationCard(proverbe: proverbeDuJour),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        value: '${proverbes.length}',
                        label: 'proverbes',
                        icon: Icons.menu_book_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        value: '${proverbes.where((p) => p.estFavori).length}',
                        label: 'favoris',
                        icon: Icons.favorite_border,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'À découvrir',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.auto_stories_outlined,
                  title: 'Explorer les proverbes',
                  subtitle: 'Parcourez et enrichissez votre collection',
                  onTap: () => widget.onNavigate(1),
                ),
                const SizedBox(height: 10),
                _ActionCard(
                  icon: Icons.lightbulb_outline,
                  title: 'Tester votre sagesse',
                  subtitle: 'Un petit quiz par catégories',
                  onTap: widget.onOpenQuiz,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CitationCard extends StatelessWidget {
  const _CitationCard({required this.proverbe});

  final Proverbe proverbe;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF245B4A),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.format_quote_rounded,
            color: Color(0xFFBFE4C9),
            size: 34,
          ),
          const SizedBox(height: 10),
          Text(
            proverbe.texte,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${proverbe.auteur}  ·  ${proverbe.categorie}',
            style: const TextStyle(
              color: Color(0xFFD4E8DB),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF36765E)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE7F1E9),
          foregroundColor: const Color(0xFF245B4A),
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class _ErreurChargement extends StatelessWidget {
  const _ErreurChargement({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Impossible de charger les proverbes.'),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}
