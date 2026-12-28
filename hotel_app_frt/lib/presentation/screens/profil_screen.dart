import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/session.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Widget _ligne(IconData icone, String titre, String valeur) => Card(
        child: ListTile(
          leading: Icon(icone),
          title: Text(titre, style: const TextStyle(fontSize: 13)),
          subtitle: Text(
            valeur,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final u = Session.utilisateur;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: u == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_off, size: 64, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      "Vous n'êtes pas connecté.\n"
                      'Réservez une chambre pour créer votre compte.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/chambres'),
                      child: const Text('Voir les chambres'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    child: Text(
                      '${u.prenom[0]}${u.nom[0]}'.toUpperCase(),
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _ligne(Icons.person, 'Nom', u.nom),
                _ligne(Icons.person_outline, 'Prénom', u.prenom),
                _ligne(Icons.phone, 'Numéro de téléphone', u.telephone),
              ],
            ),
    );
  }
}