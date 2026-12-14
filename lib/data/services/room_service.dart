import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/room_model.dart';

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
    final debut = DateTime.utc(arrivee.year, arrivee.month, arrivee.day);

    final fin = DateTime.utc(depart.year, depart.month, depart.day);

    final now = DateTime.now();
    final aujourdHui = DateTime.utc(now.year, now.month, now.day);

    final nuits = fin.difference(debut).inDays;

    if (debut.isBefore(aujourdHui)) {
      throw Exception('Date passée interdite');
    }

    if (nuits < 1 || nuits > 7) {
      throw Exception('Séjour entre 1 et 7 nuits');
    }

    // Récupérer les chambres selon la capacité
    final rooms = await getRoomsByCapacity(personnes);

    List<RoomModel> disponibles = [];

    // Parcourir les chambres
    for (final room in rooms) {
      bool disponible = true;

      // Vérifier chaque nuit
      for (int i = 0; i < nuits; i++) {
        final date = debut.add(Duration(days: i));

        final dateId = date.toIso8601String().substring(0, 10);

        final doc = await _firestore
            .collection('rooms')
            .doc(room.id)
            .collection('nuits')
            .doc(dateId)
            .get(const GetOptions(source: Source.server));

        if (doc.exists) {
          disponible = false;
          break;
        }
      }

      if (disponible) {
        disponibles.add(room);
      }
    }

    return disponibles;
  }
}
