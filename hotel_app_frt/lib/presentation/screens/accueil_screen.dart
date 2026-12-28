import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/photo_box.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Place de la photo de l'hôtel (plein écran)
          const PhotoBox(
            path: null, // ← plus tard : 'assets/images/hotel.jpg'
            radius: 0,
            label: "Photo de l'hôtel à ajouter",
          ),

          // 2. Voile sombre pour garder le texte lisible
          const ColoredBox(color: Colors.black54),

          // 3. Texte et bouton
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bienvenue',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Hotel Elbahia',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Réservez votre chambre en quelques clics.',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => context.push('/chambres'),
                      child: const Text(
                        'Voir les chambres',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}