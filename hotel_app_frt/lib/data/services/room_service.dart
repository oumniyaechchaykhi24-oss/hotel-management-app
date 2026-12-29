import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/room_model.dart';
import '../../domain/sejour.dart';

class RoomService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupérer toutes les chambres actives
  Future<List<RoomModel>> getRooms() async {
    final snapshot = await _firestore
        .collection('rooms')
        .where('active', isEqualTo: true)
        .get();

    return snapshot.docs.map((doc) {
      return RoomModel.fromMap(doc.data(), doc.id);
    }).toList();
  }

  // Récupérer une chambre par son identifiant
  Future<RoomModel?> getRoomById(String id) async {
    final doc = await _firestore.collection('rooms').doc(id).get();

    if (doc.exists) {
      return RoomModel.fromMap(doc.data()!, doc.id);
    }

    return null;
  }

  // Rechercher les chambres selon la capacité
  Future<List<RoomModel>> getRoomsByCapacity(int personnes) async {
    final rooms = await getRooms();

    return rooms.where((room) {
      return room.capacite >= personnes;
    }).toList();
  }

  // Rechercher les chambres disponibles
  Future<List<RoomModel>> getAvailableRooms(
    DateTime arrivee,
    DateTime depart, {
    int personnes = 0,
  }) async {
    final erreur = erreurSejour(arrivee, depart);
    if (erreur != null) throw Exception(erreur);
    final debut = jour(arrivee);
    final duree = nuits(debut, depart);
    final rooms = await getRoomsByCapacity(personnes);

    Future<bool> libre(RoomModel room) async {
      final calendrier = _firestore.collection('rooms').doc(room.id).collection('nuits');
      for (var i = 0; i < duree; i++) {
        final dateId = debut.add(Duration(days: i)).toIso8601String().substring(0, 10);
        final doc = await calendrier.doc(dateId)
            .get(const GetOptions(source: Source.server));
        if (doc.exists) return false;
      }
      return true;
    }

    // Limiter les lectures simultanées et s'arrêter à la première nuit occupée.
    final disponibles = <RoomModel>[];
    for (var i = 0; i < rooms.length; i += 5) {
      final groupe = rooms.skip(i).take(5).toList();
      final resultat = await Future.wait(groupe.map(libre));
      for (var j = 0; j < groupe.length; j++) {
        if (resultat[j]) disponibles.add(groupe[j]);
      }
    }
    return disponibles;
  }
}
