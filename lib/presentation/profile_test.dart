import 'package:material_ui/material_ui.dart';

import '../data/services/auth_service.dart';
import '../data/services/user_service.dart';
import '../domain/models/user_model.dart';

class ProfileTest extends StatefulWidget {
  const ProfileTest({super.key});

  @override
  State<ProfileTest> createState() => _ProfileTestState();
}

class _ProfileTestState extends State<ProfileTest> {
  final AuthService auth = AuthService();
  final UserService userService = UserService();

  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final telephoneController = TextEditingController();

  String email = '';
  bool loading = true;
  String erreur = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  // Récupérer le profil
  Future<void> loadProfile() async {
    try {
      final user = auth.currentUser;

      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      final profil = await userService.getUser(user.uid);

      if (profil == null) {
        throw Exception('Profil introuvable');
      }

      if (!mounted) return;

      setState(() {
        nomController.text = profil.nom;
        prenomController.text = profil.prenom;
        telephoneController.text = profil.telephone;
        email = profil.email;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erreur = e.toString();
        loading = false;
      });
    }
  }

  // Modifier le profil
  Future<void> updateProfile() async {
    try {
      final user = auth.currentUser;

      if (user == null) {
        throw Exception('Utilisateur non connecté');
      }

      if (nomController.text.trim().isEmpty ||
          prenomController.text.trim().isEmpty ||
          telephoneController.text.trim().isEmpty) {
        throw Exception('Veuillez remplir tous les champs');
      }

      final profil = UserModel(
        uid: user.uid,
        nom: nomController.text.trim(),
        prenom: prenomController.text.trim(),
        telephone: telephoneController.text.trim(),
        email: email,
      );

      await userService.updateUser(profil);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil modifié avec succès ✅'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    nomController.dispose();
    prenomController.dispose();
    telephoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : erreur.isNotEmpty
          ? Center(child: Text(erreur))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(25),

              child: Column(
                children: [
                  const Icon(Icons.person, size: 90),

                  const SizedBox(height: 20),

                  Text(email),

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

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: updateProfile,
                    child: const Text('Enregistrer les modifications'),
                  ),
                ],
              ),
            ),
    );
  }
}
