import '../widgets/photo_box.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/chambres_data.dart';
import '../../domain/models/chambre.dart';
import '../widgets/menu_profil.dart';

class ChambresVidesScreen extends StatelessWidget {
  const ChambresVidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final libres = chambresData.where((c) => c.disponible).toList();

    return Scaffold(
      appBar: AppBar(
       title: const Text('Chambres disponibles'),
       actions: const [MenuProfil()],     // ➕ le menu ⋯ en haut à droite
),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: libres.length,
        itemBuilder: (ctx, i) => ChambreCard(chambre: libres[i]),
      ),
    );
  }
}

class ChambreCard extends StatelessWidget {
  final Chambre chambre;
  const ChambreCard({super.key, required this.chambre});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Image à gauche
            PhotoBox(
            path: chambre.image,
            width: 100,
            height: 100,
            ),
            const SizedBox(width: 16),

            // Infos à droite
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chambre.nom,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${chambre.prixNuit.toStringAsFixed(0)} MAD / nuit',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${chambre.type} · ${chambre.capacite} pers.',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: () =>
                            context.push('/reservation/${chambre.id}'),
                        child: const Text('Réserver'),
                      ),
                      //  bouton avis
                      OutlinedButton(
                        onPressed: () => context.push('/avis/${chambre.id}'),
                        child: const Text('Avis'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}