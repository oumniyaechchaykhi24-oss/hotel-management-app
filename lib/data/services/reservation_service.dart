import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/models/reservation_model.dart';
import '../../domain/models/room_model.dart';

class ReservationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Ignorer les heures pour calculer les nuits
  DateTime _date(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  // Calculer le nombre de nuits
  int calculerNuits(DateTime arrivee, DateTime depart) {
    final debut = _date(arrivee);
    final fin = _date(depart);

    if (!fin.isAfter(debut)) {
      throw Exception("La date de départ doit être après l'arrivée");
    }

    return fin.difference(debut).inDays;
  }

  // Calculer le prix total
  double calculerPrix(RoomModel room, DateTime arrivee, DateTime depart) {
    int nuits = calculerNuits(arrivee, depart);

    return nuits * room.prix;
  }

  // Créer une réservation
  Future<void> reserver(
    RoomModel room,
    DateTime arrivee,
    DateTime depart,
  ) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Veuillez vous connecter');
    }

    final debut = _date(arrivee);
    final fin = _date(depart);

    if (debut.isBefore(_date(DateTime.now()))) {
      throw Exception('Date passée interdite');
    }

    final nuits = calculerNuits(debut, fin);

    if (nuits > 7) {
      throw Exception('Maximum 7 nuits');
    }

    final roomRef = _firestore.collection('rooms').doc(room.id);

    final reservationRef = _firestore.collection('reservations').doc();

    await _firestore.runTransaction((transaction) async {
      final chambre = await transaction.get(roomRef);

      if (!chambre.exists || chambre.data()?['active'] != true) {
        throw Exception('Chambre hors service');
      }

      final prix = (chambre.data()!['prix'] as num).toDouble();

      final references = <DocumentReference<Map<String, dynamic>>>[];

      // Vérification de chaque nuit
      for (int i = 0; i < nuits; i++) {
        final date = debut.add(Duration(days: i));

        final dateId = date.toIso8601String().substring(0, 10);

        final nuitRef = roomRef.collection('nuits').doc(dateId);

        final nuit = await transaction.get(nuitRef);

        if (nuit.exists) {
          throw Exception('Chambre indisponible le $dateId');
        }

        references.add(nuitRef);
      }

      final reservation = ReservationModel(
        id: reservationRef.id,
        userId: user.uid,
        roomId: room.id,
        dateArrivee: debut,
        dateDepart: fin,
        prixTotal: nuits * prix,
        statut: 'confirmee',
      );

      // Enregistrer la réservation
      transaction.set(reservationRef, reservation.toMap());

      // Bloquer les nuits réservées
      for (final ref in references) {
        transaction.set(ref, {'reservationId': reservationRef.id});
      }
    });
  }

  // Récupérer les réservations du client connecté
  Future<List<ReservationModel>> getMyReservations() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Veuillez vous connecter');
    }

    final snapshot = await _firestore
        .collection('reservations')
        .where('userId', isEqualTo: user.uid)
        .get();

    final reservations = snapshot.docs.map((doc) {
      return ReservationModel.fromMap(doc.data(), doc.id);
    }).toList();

    // Trier par date d'arrivée décroissante
    reservations.sort((a, b) => b.dateArrivee.compareTo(a.dateArrivee));

    return reservations;
  }

  // Annuler une réservation
  Future<void> annulerReservation(String reservationId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Veuillez vous connecter');
    }

    final reservationRef = _firestore
        .collection('reservations')
        .doc(reservationId);

    await _firestore.runTransaction((transaction) async {
      // Récupérer la réservation
      final doc = await transaction.get(reservationRef);

      if (!doc.exists) {
        throw Exception('Réservation introuvable');
      }

      final reservation = ReservationModel.fromMap(doc.data()!, doc.id);

      // Vérifier le propriétaire
      if (reservation.userId != user.uid) {
        throw Exception('Action non autorisée');
      }

      // Vérifier le statut
      if (reservation.statut != 'confirmee') {
        throw Exception('Réservation non confirmée');
      }

      // Empêcher l'annulation des séjours commencés
      if (!reservation.dateArrivee.isAfter(_date(DateTime.now()))) {
        throw Exception('Annulation impossible');
      }

      final roomRef = _firestore.collection('rooms').doc(reservation.roomId);

      final references = <DocumentReference<Map<String, dynamic>>>[];

      // Vérifier les nuits réservées
      for (int i = 0; i < reservation.nombreNuits; i++) {
        final date = reservation.dateArrivee.add(Duration(days: i));

        final dateId = date.toIso8601String().substring(0, 10);

        final nuitRef = roomRef.collection('nuits').doc(dateId);

        final nuit = await transaction.get(nuitRef);

        if (!nuit.exists || nuit.data()?['reservationId'] != reservationId) {
          throw Exception('Nuit non liée à cette réservation');
        }

        references.add(nuitRef);
      }

      // Modifier le statut
      transaction.update(reservationRef, {'statut': 'annulee'});

      // Libérer les nuits
      for (final ref in references) {
        transaction.delete(ref);
      }
    });
  }
}
