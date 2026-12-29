import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Avis {
  final String auteur;
  final int note;
  final String commentaire;
  const Avis(this.auteur, this.note, this.commentaire);

  factory Avis.fromMap(Map<String, dynamic> data) =>
      Avis(data['auteur'] as String, data['note'] as int, data['commentaire'] as String);
}

class AvisService {
  AvisService(String chambreId)
      : _avis = FirebaseFirestore.instance
            .collection('rooms').doc(chambreId).collection('avis');

  final CollectionReference<Map<String, dynamic>> _avis;

  Future<List<Avis>> lire() async {
    final result = await _avis.orderBy('creeLe', descending: true)
        .get(const GetOptions(source: Source.server));
    return result.docs.map((doc) => Avis.fromMap(doc.data())).toList();
  }

  Future<void> publier(String auteur, int note, String commentaire) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Veuillez vous connecter.');
    final ref = _avis.doc(uid);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final existant = await tx.get(ref);
      if (existant.exists) throw Exception('Vous avez déjà noté cette chambre.');
      tx.set(ref, {
        'auteur': auteur.trim(),
        'note': note,
        'commentaire': commentaire.trim(),
        'creeLe': FieldValue.serverTimestamp(),
      });
    });
  }
}
