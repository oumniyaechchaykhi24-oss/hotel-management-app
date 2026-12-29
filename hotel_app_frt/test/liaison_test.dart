import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hotel_booking/domain/models/reservation_model.dart';
import 'package:hotel_booking/domain/models/room_model.dart';
import 'package:hotel_booking/domain/sejour.dart';
import 'package:hotel_booking/presentation/router.dart';
import 'package:hotel_booking/presentation/screens/chambres_vides_screen.dart';
import 'package:hotel_booking/presentation/screens/accueil_screen.dart';

void main() {
  final date = DateTime.utc(2028, 2, 28);
  final fin = DateTime.utc(2028, 3, 1);
  final chambre = RoomModel.fromMap({
    'numero': 'B-12', 'type': 'Double', 'prix': 450.50,
    'capacite': 2, 'description': 'Balcon', 'active': true,
  }, 'room-A12');
  Map<String, dynamic> donnees() => {
    'roomId': chambre.id, 'userId': 'client-test',
    'dateArrivee': Timestamp.fromDate(date),
    'dateDepart': Timestamp.fromDate(fin),
    'statut': 'confirmee', 'prixTotal': 901,
  };

  test('Un séjour traversant le 29 février compte deux nuits', () {
    expect(nuits(date, fin), 2);
    expect(dateCourte(fin), '01/03/2028');
    expect(montant(chambre.prix), '450.50 MAD');
    expect(montant(chambre.prix * nuits(date, fin)), '901 MAD');
  });

  test('La recherche accepte 1 et 7 nuits, refuse 0, 8 et le passé', () {
    for (final n in [0, 1, 7, 8]) {
      final erreur = erreurSejour(date, date.add(Duration(days: n)),
          aujourdHui: date);
      expect(erreur == null, n == 1 || n == 7);
    }
    expect(erreurSejour(date, fin, aujourdHui: fin), isNotNull);
  });

  test('Compatibilité avec les réservations sans effectif', () {
    final r = ReservationModel.fromMap(donnees(), 'r1');
    expect(r.roomId, 'room-A12');
    expect(r.toMap().containsKey('personnes'), isFalse);
    expect(r.nombreNuits, 2);
    expect(r.annulable(date.subtract(const Duration(days: 1))), isTrue);
    expect(r.annulable(date), isFalse);
  });

  test('Un séjour annulé reste lisible et ne peut plus être annulé', () {
    final r = ReservationModel.fromMap(
        {...donnees(), 'statut': 'annulee', 'personnes': 2}, 'r2');
    expect(r.toMap()['personnes'], 2);
    expect(r.annulable(date.subtract(const Duration(days: 1))), isFalse);
  });

  test('Le retour après connexion reste interne et garde les filtres', () {
    const url = '/reservation/room-A12?personnes=2';
    expect(destination(url), url);
    expect(destination('//example.com/profil'), '/chambres');
    expect(destination('https://example.com/profil'), '/chambres');
    expect(destination('/inscription'), '/chambres');
  });

  testWidgets('Accueil Elbahia', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AccueilScreen()));
    expect(find.text('Hotel Elbahia'), findsOneWidget);
    expect(find.text('Voir les chambres'), findsOneWidget);
  });

  testWidgets('La carte affiche Firestore et relie les deux boutons',
      (tester) async {
    var action = '';
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: ChambreCard(
      chambre: chambre,
      reserver: () => action = 'reservation',
      avis: () => action = 'avis',
    ))));
    expect(find.text('Chambre B-12'), findsOneWidget);
    expect(find.text('450.50 MAD / nuit'), findsOneWidget);
    await tester.tap(find.text('Réserver'));
    expect(action, 'reservation');
    await tester.tap(find.text('Avis'));
    expect(action, 'avis');
  });
}
