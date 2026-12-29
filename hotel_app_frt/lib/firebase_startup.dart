import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_options.dart';
import 'presentation/theme/app_theme.dart';

/// Les services sont construits après l’initialisation de Firebase.
class FirebaseStartup extends StatefulWidget {
  const FirebaseStartup({
    super.key,
    required this.builder,
    this.initialize = initializeHotelFirebase,
  });

  final WidgetBuilder builder;
  final Future<void> Function() initialize;

  @override
  State<FirebaseStartup> createState() => _FirebaseStartupState();
}

class MissingFirebaseKey implements Exception {
  const MissingFirebaseKey(this.name);
  final String name;
}

Future<void> initializeHotelFirebase() async {
  final options = DefaultFirebaseOptions.currentPlatform;
  if (options.apiKey.trim().isEmpty) {
    final key = kIsWeb
        ? 'FIREBASE_WEB_API_KEY'
        : defaultTargetPlatform == TargetPlatform.android
        ? 'FIREBASE_ANDROID_API_KEY'
        : 'FIREBASE_WINDOWS_API_KEY';
    throw MissingFirebaseKey(key);
  }
  await Firebase.initializeApp(options: options);
}

class _FirebaseStartupState extends State<FirebaseStartup> {
  late Future<void> startup;

  @override
  void initState() {
    super.initState();
    startup = Future<void>.sync(widget.initialize);
  }

  void _retry() {
    setState(() {
      startup = Future<void>.sync(widget.initialize);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: startup,
      builder: (context, snapshot) {
        final ready = snapshot.connectionState == ConnectionState.done;
        if (ready && !snapshot.hasError) return widget.builder(context);
        final error = snapshot.error;
        final details = switch (error) {
          MissingFirebaseKey(:final name) =>
            'Renseignez $name dans le fichier .env à la racine du projet. '
                'Arrêtez puis relancez Flutter avec --dart-define-from-file=.env.',
          UnsupportedError() =>
            'Utilisez Chrome ou Android pour cette version.',
          _ =>
            'Vérifiez votre connexion et la configuration Firebase, '
                'puis réessayez.',
        };
        return MaterialApp(
          theme: AppTheme.dark,
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: SafeArea(
              child: Center(
                child: !ready
                    ? const CircularProgressIndicator()
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Démarrage impossible',
                                style: TextStyle(fontSize: 22),
                              ),
                              const SizedBox(height: 12),
                              Text(details, textAlign: TextAlign.center),
                              if (error is! MissingFirebaseKey &&
                                  error is! UnsupportedError) ...[
                                const SizedBox(height: 16),
                                ElevatedButton(
                                  onPressed: _retry,
                                  child: const Text('Réessayer'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
