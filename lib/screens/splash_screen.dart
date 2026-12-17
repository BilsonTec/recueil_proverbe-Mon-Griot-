import 'package:flutter/material.dart';
import 'home_navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _titre = 'Mon Griot';
  static const _police = 'ArchivoBlack'; // ou 'RussoOne'
  static const _marron = Color(0xFF6D4C41);
  static const _ocre = Color(0xFFE08E2B);
  static const _creme = Color(0xFFFFF8EC);

  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4800),
    );
    _ctrl.forward().then((_) => _allerALAccueil());
  }

  /// Progression (0 à 1) d'un effet entre [debut] et [fin]
  /// (fractions de la durée totale).
  double _t(double debut, double fin, [Curve courbe = Curves.easeOutCubic]) {
    final brut = ((_ctrl.value - debut) / (fin - debut)).clamp(0.0, 1.0);
    return courbe.transform(brut);
  }

  Future<void> _allerALAccueil() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (_, __, ___) => const HomeNavigation(),
      transitionsBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    ));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Une lettre : apparaît en fondu en montant légèrement.
  Widget _lettre(int i) {
    if (_titre[i] == ' ') return const SizedBox(width: 14);
    final debut = 0.40 + i * 0.045;
    final t = _t(debut, debut + 0.10, Curves.easeOut);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, 12 * (1 - t)),
        child: Text(
          _titre[i],
          style: const TextStyle(
            fontFamily: _police,
            fontSize: 38,
            color: _marron,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _creme,
      body: Center(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final logo = _t(0.0, 0.40, Curves.easeOutCubic);
            final logoOpacite = _t(0.0, 0.22, Curves.easeOut);
            final onde = _t(0.25, 0.70, Curves.easeOut);
            final slogan = _t(0.86, 1.0, Curves.easeIn);

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 300,
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: (1 - onde) * (onde > 0 ? 0.5 : 0),
                        child: Container(
                          width: 190 * (0.9 + 0.55 * onde),
                          height: 190 * (0.9 + 0.55 * onde),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _ocre, width: 2),
                          ),
                        ),
                      ),
                      Opacity(
                        opacity: logoOpacite,
                        child: Transform.translate(
                          offset: Offset(0, 36 * (1 - logo)),
                          child: Transform.scale(
                            scale: 0.7 + 0.3 * logo,
                            child: Image.asset(
                              'assets/logo_transparent.png',
                              width: 190,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Titre : les lettres apparaissent une à une
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(_titre.length, _lettre),
                ),
                const SizedBox(height: 12),

                Opacity(
                  opacity: slogan,
                  child: Text(
                    'La sagesse de chez nous',
                    style: TextStyle(
                      fontSize: 14,
                      color: _marron.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}