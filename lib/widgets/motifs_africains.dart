import 'package:flutter/material.dart';

class Palette {
  static const marron = Color(0xFF6D4C41);
  static const ocre = Color(0xFFE08E2B);
  static const creme = Color(0xFFFFF8EC);
  static const gris = Color(0xFFA1908A);
  static const terre = Color(0xFFC4552D); // terre cuite
  static const vert = Color(0xFF2F6B52); // vert forêt
  static const soleil = Color(0xFFF2B632);
  static const indigo = Color(0xFF263B63); // teinture indigo
}

/// Frise de triangles alternés (inspirée des tissus kente et bogolan)
class FrisePainter extends CustomPainter {
  final List<Color> couleurs;
  const FrisePainter(
      {this.couleurs = const [Palette.terre, Palette.ocre, Palette.vert]});

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final n = (size.width / h).ceil();
    for (int i = 0; i < n; i++) {
      final x = i * h;
      final path = Path();
      if (i.isEven) {
        path
          ..moveTo(x, h)
          ..lineTo(x + h / 2, 0)
          ..lineTo(x + h, h);
      } else {
        path
          ..moveTo(x, 0)
          ..lineTo(x + h / 2, h)
          ..lineTo(x + h, 0);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = couleurs[i % couleurs.length]);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Treillis de petits losanges, très léger (fond des tuiles et des stories)
class LosangesPainter extends CustomPainter {
  final Color couleur;
  final double pas;
  const LosangesPainter({required this.couleur, this.pas = 44});

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = couleur
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final point = Paint()..color = couleur;
    final r = pas / 4;
    int ligne = 0;
    for (double y = 0; y < size.height + pas; y += pas / 2, ligne++) {
      final decalage = ligne.isOdd ? pas / 2 : 0.0;
      for (double x = -pas + decalage; x < size.width + pas; x += pas) {
        final path = Path()
          ..moveTo(x, y - r)
          ..lineTo(x + r, y)
          ..lineTo(x, y + r)
          ..lineTo(x - r, y)
          ..close();
        canvas.drawPath(path, trait);
        canvas.drawCircle(Offset(x, y), 1.4, point);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Cercles concentriques dans le coin bas-droit (soleil / cauris stylisé)
class CerclesCoinPainter extends CustomPainter {
  final Color couleur;
  final double echelle;
  const CerclesCoinPainter({required this.couleur, this.echelle = 1});

  @override
  void paint(Canvas canvas, Size size) {
    final trait = Paint()
      ..color = couleur
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final centre = Offset(size.width, size.height);
    for (final r in [30.0, 52.0, 74.0, 96.0]) {
      canvas.drawCircle(centre, r * echelle, trait);
    }
    canvas.drawCircle(centre, 14 * echelle, Paint()..color = couleur);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Grand motif de fond inspiré du bogolan (tissu malien) :
/// lignes en zigzag, losanges et points, répétés en quinconce.
/// Très discret : il habille la page sans gêner la lecture.
class FondAfricainPainter extends CustomPainter {
  final Color couleur; // zigzags
  final Color accent; // losanges et points
  const FondAfricainPainter({
    this.couleur = const Color(0x126D4C41),
    this.accent = const Color(0x2EE08E2B),
  });

  @override
  void paint(Canvas canvas, Size size) {
    const t = 72.0; // taille d'une tuile du motif
    final zigzags = Path();
    final losanges = Path();
    final points = <Offset>[];

    int ligne = 0;
    for (double y = 0; y < size.height + t; y += t, ligne++) {
      // une ligne sur deux est décalée d'une demi-tuile
      for (double x = ligne.isOdd ? -t / 2 : 0.0;
          x < size.width + t;
          x += t) {
        // zigzag horizontal (continu d'une tuile à l'autre)
        zigzags.moveTo(x, y + 13);
        for (int j = 1; j <= 6; j++) {
          zigzags.lineTo(x + 12 * j, y + 18 + (j.isEven ? -5 : 5));
        }
        // losange central
        final cx = x + t / 2;
        final cy = y + 50;
        const r = 9.0;
        losanges
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r, cy)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r, cy)
          ..close();
        // deux points de chaque côté
        points
          ..add(Offset(x + 12, cy))
          ..add(Offset(x + t - 12, cy));
      }
    }

    canvas.drawPath(
      zigzags,
      Paint()
        ..color = couleur
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      losanges,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final pinceau = Paint()..color = accent;
    for (final p in points) {
      canvas.drawCircle(p, 2.2, pinceau);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}