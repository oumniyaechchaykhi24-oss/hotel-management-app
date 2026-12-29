
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'firebase_startup.dart';
import 'presentation/router.dart';
import 'presentation/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(FirebaseStartup(builder: (_) => const HotelApp()));
}

class HotelApp extends StatefulWidget {
  const HotelApp({super.key});
  @override
  State<HotelApp> createState() => _HotelAppState();
}

class _HotelAppState extends State<HotelApp> {
  final session = ValueNotifier<String?>(null);
  late final StreamSubscription<User?> changes;
  GoRouter? router;

  @override
  void initState() {
    super.initState();
    changes = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (!mounted) return;
      session.value = user?.uid;
      if (router == null) {
        setState(() => router = creerRouteur(session));
      }
    });
  }

  @override
  void dispose() {
    changes.cancel();
    router?.dispose();
    session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (router == null) {
      return MaterialApp(
        theme: AppTheme.dark,
        debugShowCheckedModeBanner: false,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Hotel Elbahia',
      theme: AppTheme.dark,
      routerConfig: router!,
    );
  }
}
