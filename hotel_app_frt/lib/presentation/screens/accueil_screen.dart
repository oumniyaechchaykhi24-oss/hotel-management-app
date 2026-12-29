import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../widgets/photo_box.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  static const Color _or = Color(0xFFC8963E); // doré

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Photo de l'hôtel
          const PhotoBox(
            path: String.fromEnvironment('HOTEL_IMAGE_URL'),
            asset: 'assets/images/hotel.jpg',
            radius: 0,
            label: "Hotel Elbahia",
          ),

          // 2. Dégradé : photo lumineuse en haut, sombre en bas
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x22000000),
                  Color(0x88000000),
                  Color(0xEE000000),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),

          // 3. Texte et bouton, avec animation d'apparition
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (context, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(
                    offset: Offset(0, 24 * (1 - v)),
                    child: child,
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: SingleChildScrollView(
                    clipBehavior: Clip.none,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Petit titre doré
                          const Text(
                            'BIENVENUE À',
                            style: TextStyle(
                              color: _or,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 4,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // Nom de l'hôtel
                          const Text(
                            'Hotel Elbahia',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'serif',
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Trait doré
                          Container(width: 60, height: 3, color: _or),
                          const SizedBox(height: 16),

                          // Accroche
                          const Text(
                            "Votre séjour d'exception commence ici.\n"
                            'Réservez votre chambre en quelques clics.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // Bouton
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFF9E79F), // reflet clair
                                    Color(0xFFD4AF37), // or
                                    Color(0xFFB8860B), // or foncé
                                    Color(0xFFE9CD6B), // reflet
                                  ],
                                  stops: [0.0, 0.35, 0.7, 1.0],
                                ),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x88D4AF37), // halo doré
                                    blurRadius: 18,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(30),
                                  onTap: () => context.go('/chambres'),
                                  child: const Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Voir les chambres',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.5,
                                              color: Color(0xFF3B2A06),
                                            ),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(
                                            Icons.arrow_forward,
                                            color: Color(0xFF3B2A06),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
