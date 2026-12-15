import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/proverbe.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static const _databaseName = 'proverbes.db';
  static const _databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = p.join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE proverbes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            texte TEXT NOT NULL,
            auteur TEXT NOT NULL,
            categorie TEXT NOT NULL,
            est_favori INTEGER NOT NULL DEFAULT 0
          )
        ''');
        final batch = db.batch();
        for (final proverbe in _proverbesInitiaux) {
          batch.insert('proverbes', proverbe.toMap());
        }
        await batch.commit(noResult: true);
      },
    );
    return _database!;
  }

  static const _proverbesInitiaux = [
    Proverbe(
      texte: 'Petit à petit, l’oiseau fait son nid.',
      categorie: 'Patience',
    ),
    Proverbe(texte: 'Après la pluie, le beau temps.', categorie: 'Espoir'),
    Proverbe(texte: 'L’habit ne fait pas le moine.', categorie: 'Sagesse'),
    Proverbe(texte: 'Qui ne risque rien n’a rien.', categorie: 'Courage'),
    Proverbe(texte: 'Mieux vaut tard que jamais.', categorie: 'Temps'),
    Proverbe(
      texte: 'La parole est d’argent, mais le silence est d’or.',
      categorie: 'Sagesse',
    ),
    Proverbe(texte: 'On récolte ce que l’on sème.', categorie: 'Vie'),
    Proverbe(
      texte: 'Pierre qui roule n’amasse pas mousse.',
      categorie: 'Voyage',
    ),
  ];

  Future<List<Proverbe>> obtenirTous() async {
    final db = await database;
    final rows = await db.query('proverbes', orderBy: 'texte COLLATE NOCASE');
    return rows.map(Proverbe.fromMap).toList();
  }

  Future<List<Proverbe>> obtenirFavoris() async {
    final db = await database;
    final rows = await db.query(
      'proverbes',
      where: 'est_favori = ?',
      whereArgs: [1],
      orderBy: 'texte COLLATE NOCASE',
    );
    return rows.map(Proverbe.fromMap).toList();
  }

  Future<int> ajouter(Proverbe proverbe) async {
    final db = await database;
    return db.insert('proverbes', proverbe.toMap());
  }

  Future<int> modifier(Proverbe proverbe) async {
    final db = await database;
    return db.update(
      'proverbes',
      proverbe.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [proverbe.id],
    );
  }

  Future<int> supprimer(int id) async {
    final db = await database;
    return db.delete('proverbes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> basculerFavori(Proverbe proverbe) async {
    final db = await database;
    return db.update(
      'proverbes',
      {'est_favori': proverbe.estFavori ? 0 : 1},
      where: 'id = ?',
      whereArgs: [proverbe.id],
    );
  }
}
