import '../domain/models/reservation_client.dart';
import '../domain/models/utilisateur.dart';

class Session {
  Session._();

  static Utilisateur? utilisateur; // null = personne n'est connecté
  static final List<ReservationClient> reservations = [];

  static bool get connecte => utilisateur != null;

  static void deconnecter() {
    utilisateur = null;
    reservations.clear();
  }
}