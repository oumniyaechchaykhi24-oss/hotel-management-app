import 'package:material_ui/material_ui.dart';

import 'profile_test.dart';
import 'reservation_test.dart';
import 'room_test.dart';
import '../data/services/auth_service.dart';

class AuthTest extends StatefulWidget {
  const AuthTest({super.key});

  @override
  State<AuthTest> createState() => _AuthTestState();
}

class _AuthTestState extends State<AuthTest> {
  final AuthService auth = AuthService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final telephoneController = TextEditingController();

  String message = '';

  Future<void> register() async {
    try {
      await auth.register(
        emailController.text,
        passwordController.text,
        nomController.text,
        prenomController.text,
        telephoneController.text,
      );

      if (!mounted) return;
      setState(() {
        message = 'Inscription réussie ✅';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        message = e.toString();
      });
    }
  }

  Future<void> login() async {
    try {
      await auth.login(emailController.text, passwordController.text);

      if (!mounted) return;
      setState(() {
        message = 'Connexion réussie ✅';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        message = e.toString();
      });
    }
  }

  Future<void> forgotPassword() async {
    try {
      if (emailController.text.trim().isEmpty) {
        setState(() {
          message = 'Veuillez saisir votre email';
        });
        return;
      }

      await auth.resetPassword(emailController.text);

      if (!mounted) return;

      setState(() {
        message = 'Si un compte existe, un lien sera envoyé par email.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        message = 'Impossible de traiter la demande. Vérifiez votre email.';
      });
    }
  }

  Future<void> logout() async {
    try {
      await auth.logout();

      if (!mounted) return;
      setState(() {
        message = 'Déconnexion réussie ✅';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        message = e.toString();
      });
    }
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    telephoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Test Backend Hotel')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),

              TextField(
                controller: prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),

              TextField(
                controller: telephoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Téléphone'),
              ),

              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mot de passe'),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: register,
                child: const Text('Inscription'),
              ),

              ElevatedButton(onPressed: login, child: const Text('Connexion')),
              TextButton(
                onPressed: forgotPassword,
                child: const Text('Mot de passe oublié ?'),
              ),

              ElevatedButton(
                onPressed: logout,
                child: const Text('Déconnexion'),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (auth.currentUser != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RoomTest()),
                    );
                  } else {
                    setState(() {
                      message = 'Veuillez vous connecter';
                    });
                  }
                },
                child: const Text('Voir les chambres'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (auth.currentUser != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ReservationTest(),
                      ),
                    );
                  } else {
                    setState(() {
                      message = 'Veuillez vous connecter';
                    });
                  }
                },
                child: const Text('Mes réservations'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (auth.currentUser != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileTest(),
                      ),
                    );
                  } else {
                    setState(() {
                      message = 'Veuillez vous connecter';
                    });
                  }
                },
                child: const Text('Mon profil'),
              ),
              Text(message),
            ],
          ),
        ),
      ),
    );
  }
}
