import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

String messageErreur(Object error) {
  if (error is FirebaseException) {
    return switch (error.code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' =>
        'Adresse e-mail ou mot de passe incorrect.',
      'email-already-in-use' => 'Ce compte existe déjà. Connectez-vous.',
      'invalid-email' => 'Vérifiez votre adresse e-mail.',
      'weak-password' => 'Choisissez un mot de passe plus robuste.',
      'too-many-requests' => 'Trop de tentatives. Réessayez plus tard.',
      'unavailable' || 'network-request-failed' =>
        'Connexion indisponible. Vérifiez votre réseau.',
      'permission-denied' => 'Accès refusé. Vérifiez le compte et les règles Firestore.',
      'operation-not-allowed' => 'Activez la connexion par e-mail dans Firebase.',
      'invalid-api-key' => 'Vérifiez la clé Firebase dans le fichier .env.',
      _ => 'Opération impossible (${error.code}). Réessayez.',
    };
  }
  if (error is Exception && error.toString().startsWith('Exception: ')) {
    return error.toString().substring(11);
  }
  return 'Les données ne sont pas disponibles. Réessayez.';
}

void informer(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

class Echec extends StatelessWidget {
  final Object erreur;
  final VoidCallback reessayer;
  const Echec(this.erreur, this.reessayer, {super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(messageErreur(erreur), textAlign: TextAlign.center),
        TextButton(onPressed: reessayer, child: const Text('Réessayer')),
      ]),
    ),
  );
}
