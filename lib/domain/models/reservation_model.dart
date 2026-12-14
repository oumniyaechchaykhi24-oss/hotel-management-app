import 'package:cloud_firestore/cloud_firestore.dart';

class ReservationModel {
  final String id;
  final String userId;
  final String roomId;
  final DateTime dateArrivee;
  final DateTime dateDepart;
  final double prixTotal;
  final String statut;

  ReservationModel({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.dateArrivee,
    required this.dateDepart,
    required this.prixTotal,
    required this.statut,
  });

  // Calcul du nombre de nuits
  int get nombreNuits {
    final debut = DateTime.utc(
      dateArrivee.year,
      dateArrivee.month,
      dateArrivee.day,
    );

    final fin = DateTime.utc(dateDepart.year, dateDepart.month, dateDepart.day);

    return fin.difference(debut).inDays;
  }

  // Conversion vers Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'roomId': roomId,
      'dateArrivee': dateArrivee,
      'dateDepart': dateDepart,
      'prixTotal': prixTotal,
      'statut': statut,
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
    );
  }
}
