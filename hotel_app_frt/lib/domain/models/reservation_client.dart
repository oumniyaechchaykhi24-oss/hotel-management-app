import 'chambre.dart';

class ReservationClient {
  final Chambre chambre;
  final DateTime debut;
  final DateTime fin;
  final int personnes;
  final double total;

  const ReservationClient({
    required this.chambre,
    required this.debut,
    required this.fin,
    required this.personnes,
    required this.total,
  });

  int get nuits => fin.difference(debut).inDays;
}