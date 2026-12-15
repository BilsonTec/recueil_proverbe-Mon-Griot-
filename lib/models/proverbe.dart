class Proverbe {
  const Proverbe({
    this.id,
    required this.texte,
    this.auteur = 'Anonyme',
    this.categorie = 'Sagesse',
    this.estFavori = false,
  });

  final int? id;
  final String texte;
  final String auteur;
  final String categorie;
  final bool estFavori;

  Proverbe copyWith({
    int? id,
    String? texte,
    String? auteur,
    String? categorie,
    bool? estFavori,
  }) => Proverbe(
    id: id ?? this.id,
    texte: texte ?? this.texte,
    auteur: auteur ?? this.auteur,
    categorie: categorie ?? this.categorie,
    estFavori: estFavori ?? this.estFavori,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'texte': texte,
    'auteur': auteur,
    'categorie': categorie,
    'est_favori': estFavori ? 1 : 0,
  };

  factory Proverbe.fromMap(Map<String, Object?> map) => Proverbe(
    id: map['id'] as int?,
    texte: map['texte'] as String,
    auteur: map['auteur'] as String? ?? 'Anonyme',
    categorie: map['categorie'] as String? ?? 'Sagesse',
    estFavori: (map['est_favori'] as int? ?? 0) == 1,
  );
}
