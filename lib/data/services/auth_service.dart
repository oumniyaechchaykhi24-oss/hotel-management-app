import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/user_model.dart';
import 'user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final UserService _userService = UserService();

  // Inscription
  Future<UserCredential> register(
    String email,
    String password,
    String nom,
    String prenom,
    String telephone,
  ) async {
    // Création du compte
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // Création de l'objet client
    UserModel user = UserModel(
      uid: credential.user!.uid,
      nom: nom.trim(),
      prenom: prenom.trim(),
      email: credential.user!.email!,
      telephone: telephone.trim(),
    );

    // Enregistrement dans Firestore
    await _userService.addUser(user);

    return credential;
  }

  // Connexion
  Future<UserCredential> login(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Déconnexion
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Utilisateur connecté
  User? get currentUser {
    return _auth.currentUser;
  }

  // Réinitialisation du mot de passe
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }
}
