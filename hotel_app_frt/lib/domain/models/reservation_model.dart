import '../sejour.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationModel {
  final String id;
  final String userId;
  final String roomId;
  final DateTime dateArrivee;
  final DateTime dateDepart;
  final double prixTotal;
  final String statut;
  final int? personnes;

  bool annulable(DateTime maintenant) => statut == 'confirmee' &&
      jour(dateArrivee).isAfter(jour(maintenant));

  ReservationModel({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.dateArrivee,
    required this.dateDepart,
    required this.prixTotal,
    required this.statut,
    this.personnes,
  });

  // Calcul du nombre de nuits
  int get nombreNuits => nuits(dateArrivee, dateDepart);

  // Conversion vers Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'roomId': roomId,
      'dateArrivee': dateArrivee,
      'dateDepart': dateDepart,
      'prixTotal': prixTotal,
      'statut': statut,
      if (personnes != null) 'personnes': personnes,
    };
  }

  // Convertir les données Firestore en objet Dart
  factory ReservationModel.fromMap(Map<String, dynamic> map, String id) {
    return ReservationModel(
      id: id,
      userId: map['userId'],
      roomId: map['roomId'],
      dateArrivee: (map['dateArrivee'] as Timestamp).toDate().toUtc(),
      dateDepart: (map['dateDepart'] as Timestamp).toDate().toUtc(),
      prixTotal: (map['prixTotal'] as num).toDouble(),
      statut: map['statut'],
      personnes: map['personnes'] as int?,
    );
  }
}
