import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/proverbe.dart';
import 'proverbes_depart.dart';

/// Seule classe qui parle à SQLite (voir le diagramme de classes).
/// Les écrans n'écrivent jamais de requête : ils appellent ces méthodes.
class DatabaseHelper {
  // Singleton : une seule instance, donc une seule connexion à la base
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get _base async => _db ??= await _ouvrir();

  // ---------- Création de la base ----------

  Future<Database> _ouvrir() async {
    final chemin = join(await getDatabasesPath(), 'mon_griot.db');
    return openDatabase(chemin, version: 1, onCreate: _creer);
  }

  /// Exécuté une seule fois, au tout premier lancement de l'application
  Future<void> _creer(Database db, int version) async {
    await db.execute('''
      CREATE TABLE proverbe (
        id_proverbe   INTEGER PRIMARY KEY AUTOINCREMENT,
        texte         TEXT NOT NULL,
        langue        TEXT NOT NULL,
        signification TEXT NOT NULL,
        favori        INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Proverbes de départ. On les insère à l'envers : la liste est triée du
    // plus récent au plus ancien, donc elle s'affichera dans l'ordre du recueil.
    final lot = db.batch();
    for (final p in proverbesDepart.reversed) {
      lot.insert('proverbe', {
        'texte': p['texte'],
        'langue': p['langue'],
        'signification': p['signification'],
        'favori': 0,
      });
    }
    await lot.commit(noResult: true);
  }

  // ---------- Ajouter / modifier / supprimer ----------

  /// Renvoie l'identifiant généré
  Future<int> insererProverbe(Proverbe p) async {
    final db = await _base;
    final valeurs = p.toMap()..remove('id_proverbe');
    return db.insert('proverbe', valeurs);
  }

  Future<int> modifierProverbe(Proverbe p) async {
    final db = await _base;
    final valeurs = p.toMap()..remove('id_proverbe');
    return db.update(
      'proverbe',
      valeurs,
      where: 'id_proverbe = ?',
      whereArgs: [p.idProverbe],
    );
  }

  Future<int> supprimerProverbe(int id) async {
    final db = await _base;
    return db.delete('proverbe', where: 'id_proverbe = ?', whereArgs: [id]);
  }

  // ---------- Lire ----------

  /// Du plus récent au plus ancien
  Future<List<Proverbe>> listerProverbes() async {
    final db = await _base;
    final lignes = await db.query('proverbe', orderBy: 'id_proverbe DESC');
    return lignes.map(Proverbe.fromMap).toList();
  }

  Future<List<Proverbe>> listerFavoris() async {
    final db = await _base;
    final lignes = await db.query(
      'proverbe',
      where: 'favori = 1',
      orderBy: 'id_proverbe DESC',
    );
    return lignes.map(Proverbe.fromMap).toList();
  }

  Future<Proverbe?> trouverParId(int id) async {
    final db = await _base;
    final lignes = await db.query(
      'proverbe',
      where: 'id_proverbe = ?',
      whereArgs: [id],
      limit: 1,
    );
    return lignes.isEmpty ? null : Proverbe.fromMap(lignes.first);
  }

  /// Un proverbe tiré au hasard (F6, F7)
  Future<Proverbe?> proverbeAleatoire() async {
    final db = await _base;
    final lignes = await db.query('proverbe', orderBy: 'RANDOM()', limit: 1);
    return lignes.isEmpty ? null : Proverbe.fromMap(lignes.first);
  }

  /// Le même proverbe toute la journée, un autre le lendemain (RG3)
  Future<Proverbe?> proverbeDuJour() async {
    final total = await compter();
    if (total == 0) return null;
    final jours = DateTime.now().difference(DateTime(2026, 1, 1)).inDays;
    final db = await _base;
    final lignes = await db.query(
      'proverbe',
      orderBy: 'id_proverbe ASC',
      limit: 1,
      offset: jours % total,
    );
    return lignes.isEmpty ? null : Proverbe.fromMap(lignes.first);
  }

  // ---------- Favoris ----------

  /// Passe de 0 à 1, ou de 1 à 0
  Future<int> basculerFavori(int id) async {
    final db = await _base;
    return db.rawUpdate(
      'UPDATE proverbe SET favori = 1 - favori WHERE id_proverbe = ?',
      [id],
    );
  }

  // ---------- Contrôles ----------

  /// Vrai si ce texte existe déjà (sans tenir compte de la casse ni des
  /// espaces autour). [idAExclure] : le proverbe en cours de modification.
  Future<bool> existeTexte(String texte, {int? idAExclure}) async {
    final db = await _base;
    final lignes = await db.query(
      'proverbe',
      columns: ['id_proverbe', 'texte'],
    );
    final cherche = texte.trim().toLowerCase();
    return lignes.any((l) =>
        l['id_proverbe'] != idAExclure &&
        (l['texte'] as String).trim().toLowerCase() == cherche);
  }

  Future<int> compter() async {
    final db = await _base;
    final r = await db.rawQuery('SELECT COUNT(*) FROM proverbe');
    return Sqflite.firstIntValue(r) ?? 0;
  }
}