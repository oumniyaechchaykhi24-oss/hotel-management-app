import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ajouter un client
  Future<void> addUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  // Récupérer un client
  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();

    if (doc.exists) {
      return UserModel.fromMap(doc.data()!);
    }

    return null;
  }

  // Modifier les informations du client
  Future<void> updateUser(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).update({
      'nom': user.nom,
      'prenom': user.prenom,
      'telephone': user.telephone,
    });
  }
}
