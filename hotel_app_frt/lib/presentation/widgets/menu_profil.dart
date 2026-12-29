import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../data/services/auth_service.dart';

import 'messages.dart';

class MenuProfil extends StatelessWidget {
  const MenuProfil({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_horiz), // ⋯ meatball
      tooltip: 'Menu',
      onSelected: (choix) async {
        switch (choix) {
          case 'profil':
            context.push('/profil');
            break;
          case 'reservations':
            context.push('/mes-reservations');
            break;
          case 'deconnexion':
            final router = GoRouter.of(context);
            final messenger = ScaffoldMessenger.of(context);
            try {
              await AuthService().logout();
              router.go('/');
              messenger.clearSnackBars();
              messenger.showSnackBar(
                const SnackBar(content: Text('Vous êtes déconnecté')),
              );
            } catch (error) {
              if (context.mounted) informer(context, messageErreur(error));
            }
            break;
        }
      },
      itemBuilder: (ctx) => const [
        PopupMenuItem<String>(
          value: 'profil',
          child: Row(children: [
            Icon(Icons.person),
            SizedBox(width: 12),
            Text('Mon profil'),
          ]),
        ),
        PopupMenuItem<String>(
          value: 'reservations',
          child: Row(children: [
            Icon(Icons.event_note),
            SizedBox(width: 12),
            Text('Mes réservations'),
          ]),
        ),
        PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'deconnexion',
          child: Row(children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 12),
            Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ]),
        ),
      ],
    );
  }
}
