class Proverbe {
  final int? idProverbe;
  final String texte;
  final String langue;
  final String signification;
  int favori; // 0 ou 1

  Proverbe({
    this.idProverbe,
    required this.texte,
    required this.langue,
    required this.signification,
    this.favori = 0,
  });

  Map<String, dynamic> toMap() => {
        'id_proverbe': idProverbe,
        'texte': texte,
        'langue': langue,
        'signification': signification,
        'favori': favori,
      };

  factory Proverbe.fromMap(Map<String, dynamic> map) => Proverbe(
        idProverbe: map['id_proverbe'] as int?,
        texte: map['texte'] as String,
        langue: map['langue'] as String,
        signification: map['signification'] as String,
        favori: map['favori'] as int,
      );
}