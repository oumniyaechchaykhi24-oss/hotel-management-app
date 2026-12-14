import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_booking/domain/models/reservation_model.dart';

void main() {
  group('Tests du nombre de nuits', () {
    test('Réservation de 3 nuits', () {
      final reservation = ReservationModel(
        id: 'res1',
        userId: 'user1',
        roomId: 'room102',
        dateArrivee: DateTime(2026, 12, 20),
        dateDepart: DateTime(2026, 12, 23),
        prixTotal: 1500,
        statut: 'confirmee',
      );

      expect(reservation.nombreNuits, 3);
    });

    test('Réservation de 1 nuit', () {
      final reservation = ReservationModel(
        id: 'res2',
        userId: 'user1',
        roomId: 'room101',
        dateArrivee: DateTime(2026, 12, 25),
        dateDepart: DateTime(2026, 12, 26),
        prixTotal: 300,
        statut: 'confirmee',
      );

      expect(reservation.nombreNuits, 1);
    });

    test('Réservation entre deux années', () {
      final reservation = ReservationModel(
        id: 'res3',
        userId: 'user1',
        roomId: 'room102',
        dateArrivee: DateTime(2026, 12, 30),
        dateDepart: DateTime(2027, 1, 2),
        prixTotal: 1500,
        statut: 'confirmee',
      );

      expect(reservation.nombreNuits, 3);
    });
  });
}
